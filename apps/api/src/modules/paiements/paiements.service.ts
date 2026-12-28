import {
  ConflictException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';

import type { MoyenPaiement } from '@dropp/database';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { CommandeService } from '../commandes/commande.service.js';
import {
  DRIVER_PAIEMENT,
  type DriverPaiement,
  type EtatFournisseur,
} from './drivers/driver-paiement.contract.js';

import { VersementsService } from './versements/versements.service.js';

/** Ne pas interroger le fournisseur plus d'une fois par intervalle. */
const INTERVALLE_VERIFICATION_MS = 3_000;

/**
 * Encaissement d'une commande en Mobile Money. Un paiement par tentative du
 * client (changement de numéro ou de moyen = nouveau paiement) ; la commande
 * est payée par le premier qui aboutit, que la nouvelle arrive par webhook
 * ou par vérification de secours.
 */
@Injectable()
export class PaiementsService {
  private readonly logger = new Logger(PaiementsService.name);
  /** Dernière vérification par paiement (mémoire locale, simple limiteur). */
  private readonly verifications = new Map<string, number>();

  constructor(
    private readonly prisma: PrismaService,
    private readonly commandes: CommandeService,
    @Inject(DRIVER_PAIEMENT) private readonly driver: DriverPaiement,
    private readonly versements: VersementsService,
  ) {}

  async initier(
    utilisateurId: string,
    commandeId: string,
    moyen: MoyenPaiement,
    telephone: string,
  ) {
    const commande = await this.prisma.commande.findFirst({
      where: { id: commandeId, utilisateurId },
      select: {
        id: true,
        statut: true,
        passageCommandeId: true,
        montantTotal: true,
        dateCreation: true,
        utilisateur: { select: { prenom: true, nom: true, email: true } },
      },
    });
    if (!commande) throw new NotFoundException('Commande introuvable.');
    if (commande.statut !== 'EN_ATTENTE_PAIEMENT') {
      throw new ConflictException('Cette commande est déjà payée ou annulée.');
    }
    const echeance =
      commande.dateCreation.getTime() + this.commandes.delaiPaiementMinutes * 60_000;
    if (Date.now() >= echeance) {
      throw new ConflictException('Le délai de paiement est dépassé.');
    }

    // L'ancienne demande n'est plus suivie ; si elle aboutit quand même, elle
    // paie la commande (voir appliquer()).
    await this.prisma.paiement.updateMany({
      where: { passageCommandeId: commande.passageCommandeId, statut: 'EN_ATTENTE' },
      data: { statut: 'ANNULE' },
    });

    const paiement = await this.prisma.paiement.create({
      data: {
        passageCommandeId: commande.passageCommandeId,
        montant: commande.montantTotal,
        moyenPaiement: moyen,
        telephone,
        devise: 'XAF',
      },
      select: { id: true },
    });

    let initie;
    try {
      initie = await this.driver.initier({
        paiementId: paiement.id,
        montant: Number(commande.montantTotal),
        moyen,
        telephone,
        description: `Commande DROPP ${commande.id.slice(0, 8).toUpperCase()}`,
        client: commande.utilisateur,
      });
    } catch (erreur) {
      await this.prisma.paiement.update({
        where: { id: paiement.id },
        data: { statut: 'ECHOUE' },
      });
      throw erreur;
    }

    await this.prisma.$transaction([
      this.prisma.tentativePaiement.create({
        data: {
          paiementId: paiement.id,
          fournisseur: this.driver.fournisseur,
          referenceFournisseur: initie.referenceFournisseur,
          montant: commande.montantTotal,
          urlPaiement: initie.urlPaiement ?? null,
        },
      }),
      this.prisma.paiement.update({
        where: { id: paiement.id },
        data: { referenceExterne: initie.referenceFournisseur },
      }),
    ]);
    if (initie.etat !== 'EN_ATTENTE') {
      await this.appliquer(initie.referenceFournisseur, initie.etat);
    }

    return {
      ...(await this.commandes.obtenir(utilisateurId, commandeId)),
      instructions: initie.instructions ?? null,
    };
  }

  /**
   * État de la commande pour l'écran « Validation Mobile Money ». Si le
   * dernier paiement est encore en attente, demande son état réel au
   * fournisseur (au cas où le webhook se perd ou tarde).
   */
  async etat(utilisateurId: string, commandeId: string) {
    const commande = await this.prisma.commande.findFirst({
      where: { id: commandeId, utilisateurId },
      select: { statut: true, passageCommandeId: true },
    });
    if (!commande) throw new NotFoundException('Commande introuvable.');

    if (commande.statut === 'EN_ATTENTE_PAIEMENT') {
      const tentative = await this.prisma.tentativePaiement.findFirst({
        where: {
          statut: 'EN_ATTENTE',
          fournisseur: this.driver.fournisseur,
          paiement: { passageCommandeId: commande.passageCommandeId, statut: 'EN_ATTENTE' },
        },
        orderBy: { dateCreation: 'desc' },
        select: { paiementId: true, referenceFournisseur: true },
      });
      if (tentative && this.peutVerifier(tentative.paiementId)) {
        try {
          const etat = await this.driver.verifier(tentative.referenceFournisseur);
          await this.appliquer(tentative.referenceFournisseur, etat);
        } catch (erreur) {
          // Le fournisseur ne répond pas : l'état connu reste affiché.
          this.logger.warn(`Vérification ${tentative.referenceFournisseur} : ${String(erreur)}`);
        }
      }
    }
    return this.commandes.obtenir(utilisateurId, commandeId);
  }

  /** Webhook du fournisseur. Toujours idempotent. */
  async recevoirWebhook(
    corpsBrut: Buffer,
    entetes: Record<string, string | string[] | undefined>,
  ): Promise<boolean> {
    const notification = this.driver.lireWebhook(corpsBrut, entetes);
    if (!notification) return false;
    if (await this.versements.appliquer(notification.referenceFournisseur, notification.etat)) {
      return true;
    }
    await this.appliquer(notification.referenceFournisseur, notification.etat);
    return true;
  }

  /**
   * Applique un état venu du fournisseur. Un SUCCES paie la commande si elle
   * l'attend encore ; sinon (annulée, ou déjà payée par un autre paiement),
   * l'argent reçu est signalé pour remboursement par le support.
   */
  async appliquer(referenceFournisseur: string, etat: EtatFournisseur): Promise<void> {
    if (etat === 'EN_ATTENTE') return;
    const tentative = await this.prisma.tentativePaiement.findUnique({
      where: {
        fournisseur_referenceFournisseur: {
          fournisseur: this.driver.fournisseur,
          referenceFournisseur,
        },
      },
      select: {
        id: true,
        statut: true,
        paiementId: true,
        paiement: { select: { passageCommandeId: true } },
      },
    });
    if (!tentative) {
      this.logger.warn(`Notification pour une référence inconnue : ${referenceFournisseur}`);
      return;
    }

    if (etat === 'ECHOUE') {
      await this.prisma.$transaction([
        this.prisma.tentativePaiement.updateMany({
          where: { id: tentative.id, statut: 'EN_ATTENTE' },
          data: { statut: 'ECHOUE' },
        }),
        this.prisma.paiement.updateMany({
          where: { id: tentative.paiementId, statut: { in: ['EN_ATTENTE', 'ANNULE'] } },
          data: { statut: 'ECHOUE' },
        }),
      ]);
      return;
    }

    // SUCCES : une seule fois par tentative.
    const maintenant = new Date();
    const [{ count }] = await this.prisma.$transaction([
      this.prisma.tentativePaiement.updateMany({
        where: { id: tentative.id, statut: { not: 'SUCCES' } },
        data: { statut: 'SUCCES', dateConfirmation: maintenant },
      }),
      this.prisma.paiement.updateMany({
        where: { id: tentative.paiementId, statut: { not: 'SUCCES' } },
        data: { statut: 'SUCCES', dateConfirmation: maintenant },
      }),
    ]);
    if (count === 0) return;

    const payee = await this.commandes.marquerPayee(
      tentative.paiement.passageCommandeId,
      tentative.paiementId,
    );
    if (!payee) {
      this.logger.error(
        `Paiement ${tentative.paiementId} reçu pour une commande qui ne l'attendait plus : remboursement manuel à faire.`,
      );
    }
  }

  private peutVerifier(paiementId: string): boolean {
    const maintenant = Date.now();
    const derniere = this.verifications.get(paiementId) ?? 0;
    if (maintenant - derniere < INTERVALLE_VERIFICATION_MS) return false;
    this.verifications.set(paiementId, maintenant);
    if (this.verifications.size > 10_000) this.verifications.clear();
    return true;
  }
}
