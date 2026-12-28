import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import type { StatutMission } from '@dropp/database';
import { PrismaService } from '../../../infrastructure/database/prisma.service.js';
import { NotificateurService } from '../../notifications/notificateur.service.js';

/**
 * Livraison côté équipe : comptes livreurs (KYC fait à la main en V1),
 * missions et attribution. Chaque action est journalisée.
 */
@Injectable()
export class AdminLivraisonService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificateur: NotificateurService,
  ) {}

  /** Passe livreur un compte existant au téléphone vérifié (ou le réactive). */
  async creerLivreur(adminId: string, telephone: string) {
    const utilisateur = await this.prisma.utilisateur.findUnique({
      where: { telephone },
      select: { id: true, statutCompte: true, telephoneVerifieLe: true },
    });
    if (!utilisateur) throw new NotFoundException('Aucun compte avec ce numéro.');
    if (utilisateur.statutCompte !== 'ACTIF' || !utilisateur.telephoneVerifieLe) {
      throw new BadRequestException('Le compte doit être actif, téléphone vérifié.');
    }
    const [livreur] = await this.prisma.$transaction([
      this.prisma.livreur.upsert({
        where: { id: utilisateur.id },
        create: { id: utilisateur.id },
        update: { statut: 'ACTIF' },
        select: { id: true, statut: true, dateCreation: true },
      }),
      this.prisma.journalAudit.create({
        data: {
          administrateurId: adminId,
          action: 'CREER_LIVREUR',
          resourceType: 'Livreur',
          resourceId: utilisateur.id,
          details: { telephone },
        },
      }),
    ]);
    return livreur;
  }

  async suspendreLivreur(adminId: string, livreurId: string, suspendre: boolean) {
    const livreur = await this.prisma.livreur.findUnique({
      where: { id: livreurId },
      select: { id: true },
    });
    if (!livreur) throw new NotFoundException('Livreur introuvable.');
    const statut = suspendre ? 'SUSPENDU' : 'ACTIF';
    await this.prisma.$transaction([
      this.prisma.livreur.update({ where: { id: livreurId }, data: { statut } }),
      this.prisma.journalAudit.create({
        data: {
          administrateurId: adminId,
          action: suspendre ? 'SUSPENDRE_LIVREUR' : 'REACTIVER_LIVREUR',
          resourceType: 'Livreur',
          resourceId: livreurId,
        },
      }),
    ]);
    return { id: livreurId, statut };
  }

  async listerLivreurs() {
    const livreurs = await this.prisma.livreur.findMany({
      orderBy: { dateCreation: 'desc' },
      select: {
        id: true,
        statut: true,
        enService: true,
        dateCreation: true,
        utilisateur: { select: { prenom: true, nom: true, telephone: true } },
        _count: { select: { missions: { where: { statut: { notIn: ['LIVREE', 'ANNULEE'] } } } } },
      },
    });
    return livreurs.map(({ _count, utilisateur, ...l }) => ({
      ...l,
      ...utilisateur,
      missionsEnCours: _count.missions,
    }));
  }

  async listerMissions(statut: StatutMission | undefined, page: number, limite: number) {
    const where = statut ? { statut } : {};
    const [missions, total] = await this.prisma.$transaction([
      this.prisma.mission.findMany({
        where,
        orderBy: { dateCreation: 'desc' },
        skip: (page - 1) * limite,
        take: limite,
        select: {
          id: true,
          commandeId: true,
          statut: true,
          tentativesCode: true,
          montantLivreur: true,
          dateCreation: true,
          dateAttribution: true,
          dateLivraison: true,
          livreur: { select: { id: true, utilisateur: { select: { prenom: true, nom: true } } } },
          commande: {
            select: {
              creneauLivraison: true,
              montantTotal: true,
              utilisateur: { select: { prenom: true, nom: true, telephone: true } },
              adresseLivraison: {
                select: { ville: true, quartier: true, lieu: true, indications: true },
              },
              // Arrêts de collecte : une boutique par sous-commande confirmée.
              sousCommandes: {
                where: { dateConfirmation: { not: null } },
                select: {
                  id: true,
                  vendeur: {
                    select: {
                      utilisateur: { select: { telephone: true } },
                      boutique: { select: { nom: true, ville: true, quartier: true } },
                    },
                  },
                  _count: { select: { etiquettes: true } },
                },
              },
            },
          },
          etiquettes: { select: { code: true, statut: true } },
        },
      }),
      this.prisma.mission.count({ where }),
    ]);
    return {
      donnees: missions.map(({ commande: { sousCommandes, utilisateur, ...commande }, ...m }) => ({
        ...m,
        montantLivreur: m.montantLivreur === null ? null : Number(m.montantLivreur),
        commande: {
          ...commande,
          montantTotal: Number(commande.montantTotal),
          client: utilisateur,
        },
        arrets: sousCommandes.map((sc) => ({
          sousCommandeId: sc.id,
          boutique: sc.vendeur.boutique?.nom ?? 'Boutique',
          ville: sc.vendeur.boutique?.ville ?? null,
          quartier: sc.vendeur.boutique?.quartier ?? null,
          telephone: sc.vendeur.utilisateur.telephone,
          colis: sc._count.etiquettes,
        })),
      })),
      pagination: { total, page, limite, pages: Math.ceil(total / limite) },
    };
  }

  /** Attribue (ou réattribue) une mission non terminée ; débloque le code. */
  async attribuer(adminId: string, missionId: string, livreurId: string) {
    const livreur = await this.prisma.livreur.findUnique({
      where: { id: livreurId },
      select: { statut: true },
    });
    if (livreur?.statut !== 'ACTIF') throw new BadRequestException('Livreur introuvable ou suspendu.');

    const [resultat] = await this.prisma.$transaction([
      this.prisma.mission.updateMany({
        where: { id: missionId, statut: { notIn: ['LIVREE', 'ANNULEE'] } },
        data: { livreurId, dateAttribution: new Date(), tentativesCode: 0 },
      }),
      this.prisma.mission.updateMany({
        where: { id: missionId, statut: 'A_ATTRIBUER' },
        data: { statut: 'ATTRIBUEE' },
      }),
      this.prisma.journalAudit.create({
        data: {
          administrateurId: adminId,
          action: 'ATTRIBUER_MISSION',
          resourceType: 'Mission',
          resourceId: missionId,
          details: { livreurId },
        },
      }),
    ]);
    if (resultat.count === 0) {
      throw new ConflictException('Mission introuvable ou déjà terminée.');
    }
    void this.notificateur.notifier({
      utilisateurId: livreurId,
      type: 'COMMANDE',
      titre: 'Nouvelle mission',
      contenu: 'Une livraison t’a été attribuée. Ouvre ta tournée.',
      donnees: { missionId },
    });
    return { id: missionId, livreurId };
  }
}
