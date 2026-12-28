import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';

import {
  Prisma,
  type MoyenPaiement,
  type OperateurMobileMoney,
  type StatutVersement,
  type TypeVersement,
} from '@dropp/database';
import { PrismaService } from '../../../infrastructure/database/prisma.service.js';
import { enregistrerOperation, operationVersement } from '../../comptabilite/ecritures.js';
import { NotificateurService } from '../../notifications/notificateur.service.js';
import {
  DRIVER_PAIEMENT,
  type DriverPaiement,
  type EtatFournisseur,
} from '../drivers/driver-paiement.contract.js';
import { normaliserTelephoneCm, TELEPHONE_CM } from '../dto/paiement.dto.js';
import type { CreerVersementDto } from './versements.dto.js';

/**
 * Une relance rejoue la même clé d'idempotence. SasPay ne dit pas combien de
 * temps il la garde : passé ce délai, il faut vérifier chez lui et clôturer.
 */
const DELAI_RELANCE_MS = 60 * 60_000;
const INTERVALLE_VERIFICATION_MS = 5 * 60_000;
const LOT = 100;

const LITIGE_OUVERT = { statut: { in: ['OUVERT', 'EN_ARBITRAGE'] } } satisfies Prisma.LitigeWhereInput;
/** Un versement non échoué occupe la source. */
const SANS_VERSEMENT = { none: { statut: { not: 'ECHOUE' } } } satisfies Prisma.VersementListRelationFilter;

const SOURCES_VENDEUR = {
  statut: 'LIBERE',
  montant: { gt: 0 },
  versements: SANS_VERSEMENT,
  sousCommande: { litiges: { none: LITIGE_OUVERT } },
} satisfies Prisma.SequestreWhereInput;

const SOURCES_LIVREUR = {
  statut: 'LIVREE',
  dateVersement: null,
  livreurId: { not: null },
  montantLivreur: { gt: 0 },
  versements: SANS_VERSEMENT,
} satisfies Prisma.MissionWhereInput;

const SOURCES_REMBOURSEMENT = {
  statut: 'EN_ATTENTE',
  montant: { gt: 0 },
  versements: SANS_VERSEMENT,
} satisfies Prisma.RemboursementWhereInput;

const personne = { id: true, prenom: true, nom: true, telephone: true } as const;
const compteMobile = { numeroMobileMoney: true, operateurMobileMoney: true } as const;

const sequestreSelect = {
  id: true,
  montant: true,
  dateLiberation: true,
  sousCommande: {
    select: {
      commandeId: true,
      vendeur: {
        select: { ...compteMobile, boutique: { select: { nom: true } }, utilisateur: { select: personne } },
      },
    },
  },
} satisfies Prisma.SequestreSelect;

const missionSelect = {
  id: true,
  commandeId: true,
  montantLivreur: true,
  dateLivraison: true,
  livreur: { select: { ...compteMobile, utilisateur: { select: personne } } },
} satisfies Prisma.MissionSelect;

const remboursementSelect = {
  id: true,
  montant: true,
  dateCreation: true,
  sousCommande: {
    select: {
      commandeId: true,
      commande: {
        select: {
          utilisateur: { select: personne },
          allocationsPaiement: {
            select: { paiement: { select: { telephone: true, moyenPaiement: true } } },
            take: 1,
          },
        },
      },
    },
  },
} satisfies Prisma.RemboursementSelect;

export type SourceVersement = {
  type: TypeVersement;
  sourceId: string;
  commandeId: string;
  beneficiaire: { id: string; nom: string; prenom: string; boutique: string | null };
  montant: number;
  /** null : aucun numéro Mobile Money camerounais, paiement manuel seulement. */
  telephone: string | null;
  /** null : opérateur impossible à deviner, à choisir. */
  moyen: MoyenPaiement | null;
  date: Date | null;
};

/** Opérateur probable d'après le numéro (indicatif : portabilité). */
export function moyenProbable(telephone: string): MoyenPaiement | null {
  const m = /^\+2376(\d)(\d)/.exec(telephone);
  if (!m) return null;
  const [a, b] = [Number(m[1]), Number(m[2])];
  if (a === 7 || (a === 5 && b <= 4) || (a === 8 && b <= 4)) return 'MOBILE_MONEY_MTN';
  if (a === 9 || (a === 5 && b >= 5) || (a === 8 && b >= 6)) return 'MOBILE_MONEY_ORANGE';
  return null;
}

function compte(
  profil: { numeroMobileMoney: string | null; operateurMobileMoney: OperateurMobileMoney | null },
  telephoneCompte: string | null,
): Pick<SourceVersement, 'telephone' | 'moyen'> {
  const numero = normaliserTelephoneCm(profil.numeroMobileMoney ?? telephoneCompte);
  if (typeof numero !== 'string' || !TELEPHONE_CM.test(numero)) return { telephone: null, moyen: null };
  const operateur = profil.numeroMobileMoney ? profil.operateurMobileMoney : null;
  return {
    telephone: numero,
    moyen: operateur
      ? operateur === 'ORANGE' ? 'MOBILE_MONEY_ORANGE' : 'MOBILE_MONEY_MTN'
      : moyenProbable(numero),
  };
}

@Injectable()
export class VersementsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(VersementsService.name);
  private minuteur?: NodeJS.Timeout;

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificateur: NotificateurService,
    @Inject(DRIVER_PAIEMENT) private readonly driver: DriverPaiement,
  ) {}

  /** Secours du webhook. Sans danger à plusieurs instances : lecture seule chez SasPay. */
  onModuleInit() {
    this.minuteur = setInterval(() => {
      void this.verifierEnCours().catch((e: unknown) =>
        this.logger.error(`Vérification des versements : ${String(e)}`),
      );
    }, INTERVALLE_VERIFICATION_MS);
    this.minuteur.unref();
  }

  onModuleDestroy() {
    clearInterval(this.minuteur);
  }

  /** Ce qui reste à payer, et les ventes gelées par un litige. */
  async aFaire() {
    const geles = {
      statut: { in: ['BLOQUE', 'LIBERE'] as const },
      versements: SANS_VERSEMENT,
      sousCommande: { litiges: { some: LITIGE_OUVERT } },
    };
    const [sequestres, missions, remboursements, gelesLus] = await Promise.all([
      this.prisma.sequestre.findMany({
        where: SOURCES_VENDEUR, select: sequestreSelect, orderBy: { dateLiberation: 'asc' }, take: LOT,
      }),
      this.prisma.mission.findMany({
        where: SOURCES_LIVREUR, select: missionSelect, orderBy: { dateLivraison: 'asc' }, take: LOT,
      }),
      this.prisma.remboursement.findMany({
        where: SOURCES_REMBOURSEMENT, select: remboursementSelect, orderBy: { dateCreation: 'asc' }, take: LOT,
      }),
      this.prisma.sequestre.findMany({
        where: { ...geles, statut: { in: [...geles.statut.in] } },
        select: {
          ...sequestreSelect,
          sousCommande: {
            select: {
              ...sequestreSelect.sousCommande.select,
              litiges: { where: LITIGE_OUVERT, select: { motif: true }, take: 1 },
            },
          },
        },
        take: LOT,
      }),
    ]);
    return {
      vendeurs: sequestres.map((s) => this.depuisSequestre(s)),
      livreurs: missions.flatMap((m) => this.depuisMission(m) ?? []),
      remboursements: remboursements.map((r) => this.depuisRemboursement(r)),
      geles: gelesLus.map((s) => ({
        ...this.depuisSequestre(s),
        motif: s.sousCommande.litiges[0]?.motif ?? null,
      })),
    };
  }

  async lister(statut: StatutVersement | undefined, page: number, limite: number) {
    const where = statut ? { statut } : {};
    const [versements, total] = await this.prisma.$transaction([
      this.prisma.versement.findMany({
        where,
        orderBy: { dateCreation: 'desc' },
        skip: (page - 1) * limite,
        take: limite,
        select: {
          id: true,
          type: true,
          statut: true,
          montant: true,
          moyenPaiement: true,
          telephone: true,
          manuel: true,
          referenceFournisseur: true,
          note: true,
          dateCreation: true,
          dateExecution: true,
          beneficiaire: { select: { id: true, prenom: true, nom: true } },
          administrateur: { select: { prenom: true, nom: true } },
        },
      }),
      this.prisma.versement.count({ where }),
    ]);
    return {
      donnees: versements.map((v) => ({
        ...v,
        montant: Number(v.montant),
        relancable: v.statut === 'EN_ATTENTE' && Date.now() - v.dateCreation.getTime() < DELAI_RELANCE_MS,
      })),
      pagination: { total, page, limite, pages: Math.ceil(total / limite) },
    };
  }

  /**
   * Paie une source. L'index unique partiel en base garantit qu'un double
   * clic, ou deux administrateurs, ne paient pas deux fois.
   */
  async creer(administrateurId: string, dto: CreerVersementDto) {
    const source = await this.chargerSource(dto.type, dto.sourceId);
    if (!source) throw new ConflictException('Déjà versé, en cours, ou pas encore payable.');

    const manuel = dto.manuel === true;
    // Un remboursement repart toujours vers le compte qui a payé.
    const moyen = dto.type === 'REMBOURSEMENT' ? source.moyen : (dto.moyen ?? source.moyen);
    if (!manuel && !source.telephone) {
      throw new BadRequestException('Aucun numéro Mobile Money camerounais : paie à la main.');
    }
    if (!manuel && !moyen) throw new BadRequestException('Choisis l’opérateur du bénéficiaire.');

    let versement;
    try {
      versement = await this.prisma.$transaction(async (tx) => {
        const cree = await tx.versement.create({
          data: {
            type: dto.type,
            beneficiaireId: source.beneficiaire.id,
            montant: source.montant,
            telephone: source.telephone ?? '',
            moyenPaiement: moyen ?? 'MOBILE_MONEY_MTN',
            manuel,
            note: dto.note ?? null,
            administrateurId,
            ...(dto.type === 'VENDEUR' && { sequestreId: dto.sourceId }),
            ...(dto.type === 'LIVREUR' && { missionId: dto.sourceId }),
            ...(dto.type === 'REMBOURSEMENT' && { remboursementId: dto.sourceId }),
          },
          select: { id: true },
        });
        await this.auditer(tx, administrateurId, 'CREER_VERSEMENT', cree.id, {
          type: dto.type, sourceId: dto.sourceId, montant: source.montant, manuel,
        });
        return cree;
      });
    } catch (erreur) {
      if (erreur instanceof Prisma.PrismaClientKnownRequestError && erreur.code === 'P2002') {
        throw new ConflictException('Un versement existe déjà pour cette ligne.');
      }
      throw erreur;
    }

    if (manuel) await this.finaliser(versement.id);
    else await this.envoyer(versement.id);
    return this.resume(versement.id);
  }

  /** Renvoie l'ordre avec la même clé d'idempotence (issue inconnue). */
  async relancer(administrateurId: string, id: string) {
    const v = await this.prisma.versement.findUnique({
      where: { id },
      select: { statut: true, dateCreation: true },
    });
    if (!v) throw new NotFoundException('Versement introuvable.');
    if (v.statut !== 'EN_ATTENTE') throw new ConflictException('Ce versement n’est plus à relancer.');
    if (Date.now() - v.dateCreation.getTime() >= DELAI_RELANCE_MS) {
      throw new ConflictException('Trop tard pour relancer : vérifie dans SasPay, puis clôture.');
    }
    await this.auditer(this.prisma, administrateurId, 'RELANCER_VERSEMENT', id);
    await this.envoyer(id);
    return this.resume(id);
  }

  /** Tranche à la main un versement sans issue, après vérification chez SasPay. */
  async cloturer(administrateurId: string, id: string, effectue: boolean, note: string) {
    const v = await this.prisma.versement.findUnique({ where: { id }, select: { statut: true } });
    if (!v) throw new NotFoundException('Versement introuvable.');
    const change = effectue ? await this.finaliser(id, note) : await this.echouer(id, note);
    if (!change) throw new ConflictException('Ce versement est déjà terminé.');
    await this.auditer(this.prisma, administrateurId, 'CLOTURER_VERSEMENT', id, { effectue, note });
    return this.resume(id);
  }

  /** Notification du fournisseur. `false` : la référence n'est pas un versement. */
  async appliquer(referenceFournisseur: string, etat: EtatFournisseur): Promise<boolean> {
    const v = await this.prisma.versement.findUnique({
      where: {
        fournisseur_referenceFournisseur: {
          fournisseur: this.driver.fournisseur,
          referenceFournisseur,
        },
      },
      select: { id: true },
    });
    if (!v) return false;
    if (etat === 'SUCCES') await this.finaliser(v.id);
    if (etat === 'ECHOUE') await this.echouer(v.id, 'Refusé par l’opérateur.');
    return true;
  }

  async verifierEnCours(): Promise<void> {
    const enCours = await this.prisma.versement.findMany({
      where: { statut: 'ENVOYE', fournisseur: this.driver.fournisseur },
      orderBy: { dateCreation: 'asc' },
      select: { referenceFournisseur: true },
      take: LOT,
    });
    for (const { referenceFournisseur } of enCours) {
      if (!referenceFournisseur) continue;
      try {
        await this.appliquer(referenceFournisseur, await this.driver.verifierTransfert(referenceFournisseur));
      } catch (erreur) {
        this.logger.warn(`Versement ${referenceFournisseur} non vérifié : ${String(erreur)}`);
      }
    }
  }

  // ── Interne ───────────────────────────────────────────────────────────────

  private async envoyer(id: string): Promise<void> {
    const v = await this.prisma.versement.findUniqueOrThrow({
      where: { id },
      select: {
        type: true,
        montant: true,
        moyenPaiement: true,
        telephone: true,
        beneficiaire: { select: { prenom: true, nom: true } },
      },
    });
    const resultat = await this.driver.transferer({
      versementId: id,
      montant: Number(v.montant),
      moyen: v.moyenPaiement,
      telephone: v.telephone,
      description: `DROPP ${v.type.toLowerCase()} ${id.slice(0, 8).toUpperCase()}`,
      beneficiaire: v.beneficiaire,
    });
    if (resultat.issue === 'REFUSE') {
      await this.echouer(id, resultat.motif);
      return;
    }
    await this.prisma.versement.updateMany({
      where: { id, statut: 'EN_ATTENTE' },
      data:
        resultat.issue === 'ACCEPTE'
          ? {
              statut: 'ENVOYE',
              fournisseur: this.driver.fournisseur,
              referenceFournisseur: resultat.referenceFournisseur,
              note: null,
            }
          : { note: resultat.motif },
    });
  }

  /** Une seule fois par versement : source soldée et écriture comptable. */
  private async finaliser(id: string, note?: string): Promise<boolean> {
    const maintenant = new Date();
    const v = await this.prisma.$transaction(async (tx) => {
      const { count } = await tx.versement.updateMany({
        where: { id, statut: { in: ['EN_ATTENTE', 'ENVOYE'] } },
        data: { statut: 'EFFECTUE', dateExecution: maintenant, ...(note && { note }) },
      });
      if (count === 0) return null;
      const lu = await tx.versement.findUniqueOrThrow({
        where: { id },
        select: {
          type: true, montant: true, beneficiaireId: true, missionId: true, remboursementId: true,
        },
      });
      if (lu.missionId) {
        await tx.mission.update({ where: { id: lu.missionId }, data: { dateVersement: maintenant } });
      }
      if (lu.remboursementId) {
        await tx.remboursement.update({
          where: { id: lu.remboursementId },
          data: { statut: 'EFFECTUE', dateExecution: maintenant },
        });
      }
      await enregistrerOperation(tx, operationVersement(id, lu.type, Number(lu.montant)));
      return lu;
    });
    if (!v) return false;
    void this.notificateur.notifier({
      utilisateurId: v.beneficiaireId,
      type: 'COMMANDE',
      titre: v.type === 'REMBOURSEMENT' ? 'Remboursement envoyé' : 'Argent versé',
      contenu: `${Number(v.montant)} FCFA t’ont été envoyés sur ton compte Mobile Money.`,
      donnees: { versementId: id },
    });
    return true;
  }

  /** La source redevient payable : un nouveau versement peut être créé. */
  private async echouer(id: string, note: string): Promise<boolean> {
    const { count } = await this.prisma.versement.updateMany({
      where: { id, statut: { in: ['EN_ATTENTE', 'ENVOYE'] } },
      data: { statut: 'ECHOUE', note },
    });
    return count > 0;
  }

  private async chargerSource(type: TypeVersement, id: string): Promise<SourceVersement | null> {
    switch (type) {
      case 'VENDEUR': {
        const s = await this.prisma.sequestre.findFirst({
          where: { id, ...SOURCES_VENDEUR }, select: sequestreSelect,
        });
        return s && this.depuisSequestre(s);
      }
      case 'LIVREUR': {
        const m = await this.prisma.mission.findFirst({
          where: { id, ...SOURCES_LIVREUR }, select: missionSelect,
        });
        return m && this.depuisMission(m);
      }
      case 'REMBOURSEMENT': {
        const r = await this.prisma.remboursement.findFirst({
          where: { id, ...SOURCES_REMBOURSEMENT }, select: remboursementSelect,
        });
        return r && this.depuisRemboursement(r);
      }
    }
  }

  private depuisSequestre(
    s: Prisma.SequestreGetPayload<{ select: typeof sequestreSelect }>,
  ): SourceVersement {
    const { utilisateur, boutique, ...profil } = s.sousCommande.vendeur;
    return {
      type: 'VENDEUR',
      sourceId: s.id,
      commandeId: s.sousCommande.commandeId,
      beneficiaire: {
        id: utilisateur.id, prenom: utilisateur.prenom, nom: utilisateur.nom, boutique: boutique?.nom ?? null,
      },
      montant: Number(s.montant),
      ...compte(profil, utilisateur.telephone),
      date: s.dateLiberation,
    };
  }

  private depuisMission(
    m: Prisma.MissionGetPayload<{ select: typeof missionSelect }>,
  ): SourceVersement | null {
    if (!m.livreur) return null;
    const { utilisateur, ...profil } = m.livreur;
    return {
      type: 'LIVREUR',
      sourceId: m.id,
      commandeId: m.commandeId,
      beneficiaire: { id: utilisateur.id, prenom: utilisateur.prenom, nom: utilisateur.nom, boutique: null },
      montant: Number(m.montantLivreur ?? 0),
      ...compte(profil, utilisateur.telephone),
      date: m.dateLivraison,
    };
  }

  private depuisRemboursement(
    r: Prisma.RemboursementGetPayload<{ select: typeof remboursementSelect }>,
  ): SourceVersement {
    const { commande, commandeId } = r.sousCommande;
    const paiement = commande.allocationsPaiement[0]?.paiement;
    return {
      type: 'REMBOURSEMENT',
      sourceId: r.id,
      commandeId,
      beneficiaire: {
        id: commande.utilisateur.id,
        prenom: commande.utilisateur.prenom,
        nom: commande.utilisateur.nom,
        boutique: null,
      },
      montant: Number(r.montant),
      telephone: paiement?.telephone ?? null,
      moyen: paiement?.moyenPaiement ?? null,
      date: r.dateCreation,
    };
  }

  private async resume(id: string) {
    const v = await this.prisma.versement.findUniqueOrThrow({
      where: { id },
      select: { id: true, statut: true, montant: true, note: true },
    });
    return { ...v, montant: Number(v.montant) };
  }

  private auditer(
    tx: Prisma.TransactionClient,
    administrateurId: string,
    action: string,
    resourceId: string,
    details?: Prisma.InputJsonObject,
  ) {
    return tx.journalAudit.create({
      data: { administrateurId, action, resourceType: 'Versement', resourceId, details },
    });
  }
}
