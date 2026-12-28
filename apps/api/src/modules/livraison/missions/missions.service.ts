import { timingSafeEqual } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import type { EtapeScan, Prisma, StatutEtiquette, StatutMission } from '@dropp/database';
import { PrismaService } from '../../../infrastructure/database/prisma.service.js';
import { NotificateurService } from '../../notifications/notificateur.service.js';
import { ParametresService } from '../../parametres/parametres.service.js';
import { enregistrerOperation, operationRemise } from '../../comptabilite/ecritures.js';
import { normaliserCodeEtiquette } from './etiquettes.js';
import type { SignalerProblemeDto } from './missions.dto.js';

/** Essais de code de remise avant blocage (déblocage par l'équipe). */
export const ESSAIS_CODE_MAX = 5;

/** Ordre d'avancement d'une étiquette. */
const RANG: Record<StatutEtiquette, number> = {
  A_COLLECTER: 0,
  COLLECTE: 1,
  AU_HUB: 2,
  A_REMETTRE: 3,
  REMIS: 4,
};

/** Pour chaque scan : état attendu avant, état après. */
const TRANSITION: Record<EtapeScan, { avant: StatutEtiquette; apres: StatutEtiquette }> = {
  COLLECTE: { avant: 'A_COLLECTER', apres: 'COLLECTE' },
  HUB: { avant: 'COLLECTE', apres: 'AU_HUB' },
  REMISE: { avant: 'AU_HUB', apres: 'A_REMETTRE' },
};

const MISSIONS_TERMINEES: StatutMission[] = ['LIVREE', 'ANNULEE'];

const etiquetteSelect = {
  id: true,
  code: true,
  statut: true,
  sousCommandeId: true,
  ligne: { select: { nomProduitSnapshot: true, quantite: true, varianteSnapshot: true } },
} as const;

type EtiquetteLue = Prisma.EtiquetteColisGetPayload<{ select: typeof etiquetteSelect }>;

function presenterEtiquette(e: EtiquetteLue) {
  return {
    id: e.id,
    code: e.code,
    statut: e.statut,
    nom: e.ligne.nomProduitSnapshot,
    quantite: e.ligne.quantite,
    varianteSnapshot: e.ligne.varianteSnapshot,
  };
}

/** Début de la journée à Douala (UTC+1, sans heure d'été). */
function debutDuJour(maintenant = new Date()): Date {
  const decalage = 60 * 60_000;
  const local = new Date(maintenant.getTime() + decalage);
  local.setUTCHours(0, 0, 0, 0);
  return new Date(local.getTime() - decalage);
}

@Injectable()
export class MissionsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificateur: NotificateurService,
    private readonly parametres: ParametresService,
  ) {}

  // ── Livreur ───────────────────────────────────────────────────────────────

  async service(livreurId: string) {
    return this.prisma.livreur.findUniqueOrThrow({
      where: { id: livreurId },
      select: { enService: true },
    });
  }

  /** En service / hors service : guide l'équipe pour attribuer les missions. */
  async changerService(livreurId: string, enService: boolean) {
    return this.prisma.livreur.update({
      where: { id: livreurId },
      data: { enService },
      select: { enService: true },
    });
  }

  /** Missions du jour : en cours, plus celles livrées aujourd'hui. */
  async missionsDuJour(livreurId: string) {
    const missions = await this.prisma.mission.findMany({
      where: {
        livreurId,
        OR: [
          { statut: { notIn: MISSIONS_TERMINEES } },
          { statut: 'LIVREE', dateLivraison: { gte: debutDuJour() } },
        ],
      },
      orderBy: [{ dateAttribution: 'asc' }],
      select: {
        id: true,
        statut: true,
        montantLivreur: true,
        dateAttribution: true,
        commande: {
          select: {
            creneauLivraison: true,
            fraisLivraison: true,
            adresseLivraison: { select: { quartier: true, ville: true } },
          },
        },
        etiquettes: { select: { statut: true, sousCommandeId: true } },
      },
    });
    const part = await this.parametres.lire('livraison.part_livreur');
    return missions.map((m) => ({
      id: m.id,
      statut: m.statut,
      creneau: m.commande.creneauLivraison,
      quartier: m.commande.adresseLivraison?.quartier ?? null,
      ville: m.commande.adresseLivraison?.ville ?? null,
      nombreBoutiques: new Set(m.etiquettes.map((e) => e.sousCommandeId)).size,
      nombreColis: m.etiquettes.length,
      colisRestants: m.etiquettes.filter((e) => e.statut !== 'REMIS').length,
      montantLivreur:
        m.montantLivreur === null
          ? Math.round(Number(m.commande.fraisLivraison) * part)
          : Number(m.montantLivreur),
      dateAttribution: m.dateAttribution,
    }));
  }

  /** Tournée d'une mission : collecte chez chaque boutique, hub, remise. */
  async mission(livreurId: string, missionId: string) {
    const m = await this.prisma.mission.findFirst({
      where: { id: missionId, livreurId },
      select: {
        id: true,
        statut: true,
        montantLivreur: true,
        tentativesCode: true,
        dateLivraison: true,
        hub: { select: { nom: true, adresse: true, ville: true } },
        etiquettes: { select: etiquetteSelect, orderBy: { code: 'asc' } },
        commande: {
          select: {
            creneauLivraison: true,
            fraisLivraison: true,
            utilisateur: { select: { prenom: true, nom: true, telephone: true } },
            adresseLivraison: {
              select: { ville: true, quartier: true, lieu: true, indications: true },
            },
            sousCommandes: {
              where: { statut: { not: 'ANNULEE' } },
              select: {
                id: true,
                statut: true,
                vendeur: {
                  select: {
                    utilisateur: { select: { telephone: true } },
                    boutique: { select: { nom: true, quartier: true, ville: true } },
                  },
                },
              },
            },
          },
        },
      },
    });
    if (!m) throw new NotFoundException('Mission introuvable.');
    const part = await this.parametres.lire('livraison.part_livreur');
    const c = m.commande;

    return {
      id: m.id,
      statut: m.statut,
      montantLivreur:
        m.montantLivreur === null
          ? Math.round(Number(c.fraisLivraison) * part)
          : Number(m.montantLivreur),
      essaisCodeRestants: Math.max(0, ESSAIS_CODE_MAX - m.tentativesCode),
      dateLivraison: m.dateLivraison,
      creneau: c.creneauLivraison,
      collectes: c.sousCommandes.map((sc) => ({
        sousCommandeId: sc.id,
        // NOUVELLE : le vendeur n'a pas encore confirmé, rien à collecter.
        statutVente: sc.statut,
        boutique: {
          nom: sc.vendeur.boutique?.nom ?? null,
          quartier: sc.vendeur.boutique?.quartier ?? null,
          ville: sc.vendeur.boutique?.ville ?? null,
          telephone: sc.vendeur.utilisateur.telephone,
        },
        colis: m.etiquettes
          .filter((e) => e.sousCommandeId === sc.id)
          .map(presenterEtiquette),
      })),
      hub: m.hub,
      remise: {
        client: {
          prenom: c.utilisateur.prenom,
          nom: c.utilisateur.nom,
          telephone: c.utilisateur.telephone,
        },
        adresse: c.adresseLivraison,
      },
    };
  }

  /**
   * Un scan fait avancer un colis d'une étape. Rejouer le même scan est sans
   * effet (`deja: true`) ; sauter une étape est refusé.
   */
  async scanner(livreurId: string, saisie: string, etape: EtapeScan) {
    const code = normaliserCodeEtiquette(saisie);
    const { avant, apres } = TRANSITION[etape];

    const resultat = await this.prisma.$transaction(async (tx) => {
      const etiquette = await tx.etiquetteColis.findUnique({
        where: { code },
        select: {
          ...etiquetteSelect,
          missionId: true,
          mission: { select: { livreurId: true, statut: true, commandeId: true } },
          sousCommande: { select: { statut: true } },
        },
      });
      if (!etiquette) throw new NotFoundException('Étiquette inconnue.');
      if (etiquette.mission.livreurId !== livreurId) {
        throw new ForbiddenException('Ce colis ne fait pas partie de tes missions.');
      }
      if (MISSIONS_TERMINEES.includes(etiquette.mission.statut)) {
        throw new ConflictException('Cette mission est terminée.');
      }
      if (etiquette.sousCommande.statut === 'ANNULEE') {
        throw new ConflictException('Cette vente a été annulée : ne prends pas ce colis.');
      }
      if (etiquette.statut === apres) {
        return { etiquette, deja: true };
      }
      if (etiquette.statut !== avant) {
        throw new ConflictException(
          RANG[etiquette.statut] > RANG[apres]
            ? 'Ce colis a déjà passé cette étape.'
            : 'Ce colis n’a pas encore passé l’étape précédente.',
        );
      }
      if (etape === 'REMISE') {
        // Un seul colis remis au client : tout doit être passé au hub.
        const enRetard = await tx.etiquetteColis.count({
          where: {
            missionId: etiquette.missionId,
            statut: { in: ['A_COLLECTER', 'COLLECTE'] },
            sousCommande: { statut: { not: 'ANNULEE' } },
          },
        });
        const nonConfirmees = await tx.sousCommande.count({
          where: { commandeId: etiquette.mission.commandeId, statut: 'NOUVELLE' },
        });
        if (enRetard > 0 || nonConfirmees > 0) {
          throw new ConflictException('Des colis de cette commande ne sont pas encore passés au hub.');
        }
      }

      const maintenant = new Date();
      const { count } = await tx.etiquetteColis.updateMany({
        where: { id: etiquette.id, statut: avant },
        data: {
          statut: apres,
          ...(etape === 'COLLECTE' && { dateCollecte: maintenant }),
          ...(etape === 'HUB' && { dateHub: maintenant }),
          ...(etape === 'REMISE' && { dateRemise: maintenant }),
        },
      });
      if (count === 0) return { etiquette: { ...etiquette, statut: apres }, deja: true };
      await tx.scanColis.create({
        data: { etiquetteId: etiquette.id, livreurId, etape, date: maintenant },
      });

      if (etape === 'COLLECTE') {
        await this.marquerExpediees(tx, etiquette.sousCommandeId, etiquette.mission.commandeId);
      }
      await this.recalculerStatut(tx, etiquette.missionId, etiquette.mission.commandeId);
      return { etiquette: { ...etiquette, statut: apres }, deja: false };
    });

    const mission = await this.prisma.mission.findUniqueOrThrow({
      where: { id: resultat.etiquette.missionId },
      select: { id: true, statut: true },
    });
    return {
      deja: resultat.deja,
      etiquette: presenterEtiquette(resultat.etiquette),
      mission,
    };
  }

  /**
   * Remise au client : tous les colis scannés chez lui, puis son code à
   * 4 chiffres. La commande est livrée, l'argent des vendeurs sera libéré
   * après le délai de séquestre sans litige.
   */
  async remettre(livreurId: string, missionId: string, code: string) {
    const mission = await this.prisma.mission.findFirst({
      where: { id: missionId, livreurId },
      select: { id: true, statut: true, codeRemise: true, tentativesCode: true, commandeId: true },
    });
    if (!mission) throw new NotFoundException('Mission introuvable.');
    if (mission.statut === 'LIVREE') throw new ConflictException('Cette commande est déjà livrée.');
    if (mission.statut !== 'EN_REMISE') {
      throw new ConflictException('Scanne d’abord tous les colis chez le client.');
    }
    if (mission.tentativesCode >= ESSAIS_CODE_MAX) {
      throw new ConflictException('Trop d’essais : appelle le support DROPP pour débloquer la remise.');
    }
    const restants = await this.prisma.etiquetteColis.count({
      where: {
        missionId,
        statut: { not: 'A_REMETTRE' },
        sousCommande: { statut: { not: 'ANNULEE' } },
      },
    });
    if (restants > 0) {
      throw new ConflictException('Scanne d’abord tous les colis chez le client.');
    }

    const saisi = Buffer.from(code.padEnd(4).slice(0, 4));
    if (!timingSafeEqual(saisi, Buffer.from(mission.codeRemise))) {
      const { tentativesCode } = await this.prisma.mission.update({
        where: { id: missionId },
        data: { tentativesCode: { increment: 1 } },
        select: { tentativesCode: true },
      });
      const reste = Math.max(0, ESSAIS_CODE_MAX - tentativesCode);
      throw new BadRequestException(
        reste > 0
          ? `Code incorrect. Encore ${reste} essai${reste > 1 ? 's' : ''}.`
          : 'Code incorrect. Remise bloquée : appelle le support DROPP.',
      );
    }

    const part = await this.parametres.lire('livraison.part_livreur');
    const jours = await this.parametres.lire('sequestre.delai_liberation_jours');
    const maintenant = new Date();
    const liberation = new Date(maintenant.getTime() + jours * 86_400_000);

    const livree = await this.prisma.$transaction(async (tx) => {
      const { count } = await tx.mission.updateMany({
        where: { id: missionId, statut: 'EN_REMISE' },
        data: { statut: 'LIVREE', dateLivraison: maintenant },
      });
      if (count === 0) return null;

      await tx.etiquetteColis.updateMany({
        where: { missionId, statut: 'A_REMETTRE' },
        data: { statut: 'REMIS' },
      });
      const ventes = await tx.sousCommande.findMany({
        where: { commandeId: mission.commandeId, statut: { in: ['EN_COURS', 'EXPEDIEE'] } },
        select: { id: true, vendeurId: true, fraisLivraison: true },
      });
      const ids = ventes.map((v) => v.id);
      await tx.sousCommande.updateMany({
        where: { id: { in: ids } },
        data: { statut: 'LIVREE' },
      });
      await tx.commande.update({
        where: { id: mission.commandeId },
        data: { statut: 'LIVREE' },
      });
      await tx.sequestre.updateMany({
        where: { sousCommandeId: { in: ids }, statut: 'BLOQUE' },
        data: { dateLiberationPrevue: liberation },
      });
      const frais = ventes.reduce((s, v) => s + Number(v.fraisLivraison), 0);
      const montantLivreur = Math.round(frais * part);
      await tx.mission.update({ where: { id: missionId }, data: { montantLivreur } });
      await enregistrerOperation(tx, operationRemise(missionId, frais, montantLivreur));
      return tx.commande.findUniqueOrThrow({
        where: { id: mission.commandeId },
        select: { id: true, utilisateurId: true, sousCommandes: { where: { id: { in: ids } }, select: { vendeurId: true, id: true } } },
      });
    });
    if (!livree) throw new ConflictException('Cette commande est déjà livrée.');

    void this.notificateur.notifier({
      utilisateurId: livree.utilisateurId,
      type: 'COMMANDE',
      titre: 'Commande livrée',
      contenu: 'Bonne réception ! Un souci avec un article ? Signale-le depuis ta commande.',
      donnees: { commandeId: livree.id },
    });
    for (const sc of livree.sousCommandes) {
      void this.notificateur.notifier({
        utilisateurId: sc.vendeurId,
        type: 'COMMANDE',
        titre: 'Commande livrée',
        contenu: `Ton argent sera disponible dans ${jours * 24} h, sauf litige.`,
        donnees: { sousCommandeId: sc.id },
      });
    }
    return this.mission(livreurId, missionId);
  }

  /** Gains : missions livrées, versées ou en attente de versement. */
  async gains(livreurId: string) {
    const missions = await this.prisma.mission.findMany({
      where: { livreurId, statut: 'LIVREE' },
      orderBy: { dateLivraison: 'desc' },
      select: {
        id: true,
        montantLivreur: true,
        dateLivraison: true,
        dateVersement: true,
        commande: { select: { adresseLivraison: { select: { quartier: true } } } },
      },
    });
    const somme = (verse: boolean) =>
      missions
        .filter((m) => (m.dateVersement !== null) === verse)
        .reduce((s, m) => s + Number(m.montantLivreur ?? 0), 0);
    const jour = debutDuJour();
    return {
      enAttente: somme(false),
      verse: somme(true),
      aujourdhui: missions
        .filter((m) => m.dateLivraison && m.dateLivraison >= jour)
        .reduce((s, m) => s + Number(m.montantLivreur ?? 0), 0),
      livraisons: missions.length,
      missions: missions.slice(0, 50).map((m) => ({
        id: m.id,
        montant: Number(m.montantLivreur ?? 0),
        dateLivraison: m.dateLivraison,
        dateVersement: m.dateVersement,
        quartier: m.commande.adresseLivraison?.quartier ?? null,
      })),
    };
  }

  // ── Client ────────────────────────────────────────────────────────────────

  /** Suivi pour l'écran commande : état, livreur, code de remise. */
  async suivi(commandeId: string) {
    const m = await this.prisma.mission.findUnique({
      where: { commandeId },
      select: {
        statut: true,
        codeRemise: true,
        dateLivraison: true,
        livreur: { select: { utilisateur: { select: { prenom: true, telephone: true } } } },
      },
    });
    if (!m) return null;
    const terminee = MISSIONS_TERMINEES.includes(m.statut);
    return {
      statut: m.statut,
      // Le code ne sert plus une fois la commande livrée.
      codeRemise: terminee ? null : m.codeRemise,
      dateLivraison: m.dateLivraison,
      livreur: m.livreur && {
        prenom: m.livreur.utilisateur.prenom,
        telephone: terminee ? null : m.livreur.utilisateur.telephone,
      },
    };
  }

  /**
   * « Signaler un problème » : ouvre un litige sur la part d'une boutique.
   * Tant qu'il est ouvert, l'argent de cette boutique reste bloqué ; le
   * support le traite (écrans complets en V1.1).
   */
  async signalerProbleme(utilisateurId: string, commandeId: string, dto: SignalerProblemeDto) {
    const vente = await this.prisma.sousCommande.findFirst({
      where: { id: dto.sousCommandeId, commandeId, commande: { utilisateurId } },
      select: {
        id: true,
        statut: true,
        vendeurId: true,
        sequestres: { select: { statut: true } },
        litiges: { where: { statut: { in: ['OUVERT', 'EN_ARBITRAGE'] } }, select: { id: true } },
      },
    });
    if (!vente) throw new NotFoundException('Commande introuvable.');
    if (!['EN_COURS', 'EXPEDIEE', 'LIVREE'].includes(vente.statut)) {
      throw new ConflictException('Cette partie de la commande ne peut pas faire l’objet d’un signalement.');
    }
    if (vente.sequestres.some((s) => s.statut === 'LIBERE')) {
      throw new ConflictException('Le délai de signalement est dépassé : contacte le support.');
    }
    if (vente.litiges.length > 0) {
      throw new ConflictException('Un signalement est déjà en cours pour cette boutique.');
    }

    const litige = await this.prisma.litige.create({
      data: {
        sousCommandeId: vente.id,
        utilisateurId,
        motif: `${dto.motif} — ${dto.description.trim()}`,
      },
      select: { id: true, statut: true, dateCreation: true },
    });
    void this.notificateur.notifier({
      utilisateurId: vente.vendeurId,
      type: 'COMMANDE',
      titre: 'Un client a signalé un problème',
      contenu: 'Le support DROPP va te contacter. Le paiement de cette vente est suspendu.',
      donnees: { sousCommandeId: vente.id },
    });
    return litige;
  }

  // ── Interne ───────────────────────────────────────────────────────────────

  /** Une vente dont tous les colis sont collectés part : EXPEDIEE. */
  private async marquerExpediees(
    tx: Prisma.TransactionClient,
    sousCommandeId: string,
    commandeId: string,
  ) {
    const aCollecter = await tx.etiquetteColis.count({
      where: { sousCommandeId, statut: 'A_COLLECTER' },
    });
    if (aCollecter > 0) return;
    await tx.sousCommande.updateMany({
      where: { id: sousCommandeId, statut: 'EN_COURS' },
      data: { statut: 'EXPEDIEE' },
    });
    const enPreparation = await tx.sousCommande.count({
      where: { commandeId, statut: { in: ['NOUVELLE', 'EN_COURS'] } },
    });
    if (enPreparation === 0) {
      await tx.commande.updateMany({
        where: { id: commandeId, statut: { in: ['NOUVELLE', 'EN_COURS'] } },
        data: { statut: 'EXPEDIEE' },
      });
    }
  }

  /** Statut de la mission déduit de l'avancement de ses colis. */
  private async recalculerStatut(
    tx: Prisma.TransactionClient,
    missionId: string,
    commandeId: string,
  ) {
    const etiquettes = await tx.etiquetteColis.findMany({
      where: { missionId, sousCommande: { statut: { not: 'ANNULEE' } } },
      select: { statut: true },
    });
    const nonConfirmees = await tx.sousCommande.count({
      where: { commandeId, statut: 'NOUVELLE' },
    });
    const rangMin = Math.min(...etiquettes.map((e) => RANG[e.statut]));
    let statut: StatutMission = 'EN_COLLECTE';
    if (nonConfirmees === 0 && rangMin >= RANG.AU_HUB) {
      statut = etiquettes.some((e) => e.statut === 'A_REMETTRE') ? 'EN_REMISE' : 'AU_HUB';
    }
    await tx.mission.updateMany({
      where: { id: missionId, statut: { notIn: MISSIONS_TERMINEES } },
      data: { statut },
    });
  }
}
