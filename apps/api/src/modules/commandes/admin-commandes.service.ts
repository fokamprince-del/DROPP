import { Injectable, NotFoundException } from '@nestjs/common';

import type { Prisma, StatutCommande } from '@dropp/database';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';

@Injectable()
export class AdminCommandesService {
  constructor(private readonly prisma: PrismaService) {}

  /** Recherche par nom ou téléphone du client, ou par nom de boutique. */
  async lister(p: { statut?: StatutCommande; recherche?: string; page: number; limite: number }) {
    const contient = p.recherche ? { contains: p.recherche, mode: 'insensitive' as const } : null;
    const where: Prisma.CommandeWhereInput = {
      ...(p.statut && { statut: p.statut }),
      ...(contient && {
        OR: [
          { utilisateur: { OR: [{ nom: contient }, { prenom: contient }, { telephone: contient }] } },
          { sousCommandes: { some: { vendeur: { boutique: { nom: contient } } } } },
        ],
      }),
    };
    const [commandes, total] = await this.prisma.$transaction([
      this.prisma.commande.findMany({
        where,
        orderBy: { dateCreation: 'desc' },
        skip: (p.page - 1) * p.limite,
        take: p.limite,
        select: {
          id: true,
          statut: true,
          montantTotal: true,
          dateCreation: true,
          utilisateur: { select: { prenom: true, nom: true, telephone: true } },
          mission: { select: { statut: true } },
          sousCommandes: { select: { vendeur: { select: { boutique: { select: { nom: true } } } } } },
        },
      }),
      this.prisma.commande.count({ where }),
    ]);
    return {
      donnees: commandes.map(({ sousCommandes, utilisateur, mission, ...c }) => ({
        ...c,
        montantTotal: Number(c.montantTotal),
        client: utilisateur,
        statutMission: mission?.statut ?? null,
        boutiques: sousCommandes.map((sc) => sc.vendeur.boutique?.nom ?? 'Boutique'),
      })),
      pagination: { total, page: p.page, limite: p.limite, pages: Math.ceil(total / p.limite) },
    };
  }

  /** Détail : ventes, paiements, litiges et chaque scan. Sans le code de remise. */
  async detail(id: string) {
    const c = await this.prisma.commande.findUnique({
      where: { id },
      select: {
        id: true,
        statut: true,
        montantTotal: true,
        fraisLivraison: true,
        creneauLivraison: true,
        dateCreation: true,
        utilisateur: { select: { prenom: true, nom: true, telephone: true } },
        adresseLivraison: { select: { ville: true, quartier: true, lieu: true, indications: true } },
        passageCommande: {
          select: {
            paiements: {
              orderBy: { dateCreation: 'asc' },
              select: {
                id: true, statut: true, montant: true, moyenPaiement: true, telephone: true,
                referenceExterne: true, dateCreation: true,
              },
            },
          },
        },
        mission: {
          select: {
            statut: true,
            livreur: { select: { utilisateur: { select: { prenom: true, nom: true, telephone: true } } } },
          },
        },
        sousCommandes: {
          select: {
            id: true,
            statut: true,
            sousTotal: true,
            fraisLivraison: true,
            montantCommission: true,
            montantNetVendeur: true,
            motifRefus: true,
            vendeur: { select: { boutique: { select: { nom: true } } } },
            sequestres: { select: { statut: true, dateLiberation: true, dateLiberationPrevue: true } },
            litiges: { select: { id: true, motif: true, statut: true, dateCreation: true } },
            lignes: { select: { id: true, nomProduitSnapshot: true, quantite: true, prixUnitaire: true } },
            etiquettes: {
              select: {
                code: true,
                statut: true,
                ligneId: true,
                scans: {
                  orderBy: { date: 'asc' },
                  select: {
                    etape: true,
                    date: true,
                    livreur: { select: { utilisateur: { select: { prenom: true, nom: true } } } },
                  },
                },
              },
            },
          },
        },
      },
    });
    if (!c) throw new NotFoundException('Commande introuvable.');
    return {
      id: c.id,
      statut: c.statut,
      montantTotal: Number(c.montantTotal),
      fraisLivraison: Number(c.fraisLivraison),
      creneauLivraison: c.creneauLivraison,
      dateCreation: c.dateCreation,
      client: c.utilisateur,
      adresse: c.adresseLivraison,
      paiements: c.passageCommande.paiements.map((p) => ({ ...p, montant: Number(p.montant) })),
      mission: c.mission && { statut: c.mission.statut, livreur: c.mission.livreur?.utilisateur ?? null },
      ventes: c.sousCommandes.map((sc) => ({
        id: sc.id,
        statut: sc.statut,
        boutique: sc.vendeur.boutique?.nom ?? 'Boutique',
        sousTotal: Number(sc.sousTotal),
        fraisLivraison: Number(sc.fraisLivraison),
        commission: Number(sc.montantCommission),
        net: Number(sc.montantNetVendeur),
        motifRefus: sc.motifRefus,
        sequestre: sc.sequestres[0] ?? null,
        litiges: sc.litiges,
        articles: sc.lignes.map((l) => {
          const etiquette = sc.etiquettes.find((e) => e.ligneId === l.id);
          return {
            id: l.id,
            nom: l.nomProduitSnapshot,
            quantite: l.quantite,
            prixUnitaire: Number(l.prixUnitaire),
            etiquette: etiquette && {
              code: etiquette.code,
              statut: etiquette.statut,
              scans: etiquette.scans.map((s) => ({
                etape: s.etape,
                date: s.date,
                livreur: `${s.livreur.utilisateur.prenom} ${s.livreur.utilisateur.nom}`,
              })),
            },
          };
        }),
      })),
    };
  }
}
