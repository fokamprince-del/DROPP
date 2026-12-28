import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { InjectQueue } from '@nestjs/bullmq';
import { ConfigService } from '@nestjs/config';
import type { Queue } from 'bullmq';

import {
  JOB_COMMANDE,
  QUEUE_COMMANDE,
  type JobExpirationPassage,
} from '@dropp/contrats';

import { Prisma, type StatutCommande, type StatutLitige } from '@dropp/database';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { NotificateurService } from '../notifications/notificateur.service.js';
import { BOUTIQUE_VISIBLE } from '../shops/boutique-visible.js';
import { CommissionService } from '../parametres/commission.service.js';
import {
  enregistrerOperation,
  operationAnnulationVente,
  operationLiberation,
  operationPaiement,
} from '../comptabilite/ecritures.js';
import { ParametresService } from '../parametres/parametres.service.js';
import { FraisLivraisonService, fraisBoutique, type Bareme } from '../livraison/frais-livraison.service.js';
import { preparerLivraison } from '../livraison/missions/etiquettes.js';
import { MissionsService } from '../livraison/missions/missions.service.js';
import type { PasserCommandeDto } from './dto/commande.dto.js';

const ligneSelect = {
  id: true,
  produitId: true,
  nomProduitSnapshot: true,
  quantite: true,
  prixUnitaire: true,
  varianteSnapshot: true,
  // Étiquette QR (code à coller par le vendeur) et avancement de l'article.
  etiquette: { select: { code: true, statut: true } },
} as const;

/** Un litige ouvert suspend la libération de l'argent de la vente. */
const LITIGES_OUVERTS: StatutLitige[] = ['OUVERT', 'EN_ARBITRAGE'];

const commandeSelect = {
  id: true,
  statut: true,
  montantTotal: true,
  fraisLivraison: true,
  creneauLivraison: true,
  devise: true,
  dateCreation: true,
  passageCommandeId: true,
  zoneLivraison: { select: { id: true, nom: true, ville: true } },
  adresseLivraison: { select: { ville: true, quartier: true, lieu: true, indications: true } },
  sousCommandes: {
    select: {
      id: true,
      vendeurId: true,
      statut: true,
      sousTotal: true,
      fraisLivraison: true,
      montantTotal: true,
      dateLimiteConfirmation: true,
      dateConfirmation: true,
      motifRefus: true,
      vendeur: { select: { boutique: { select: { nom: true } } } },
      lignes: { select: ligneSelect },
      litiges: {
        where: { statut: { in: LITIGES_OUVERTS } },
        select: { id: true, statut: true, dateCreation: true },
        take: 1,
      },
    },
  },
} as const;

/** Marge avant que le balayage ne rattrape une expiration non traitée. */
const MARGE_BALAYAGE_MS = 5 * 60_000;
const LOT_BALAYAGE = 100;

/** Dernier paiement d'une commande, tel que l'app l'affiche. */
const paiementSelect = {
  id: true,
  statut: true,
  moyenPaiement: true,
  telephone: true,
  montant: true,
  dateCreation: true,
  dateConfirmation: true,
  tentatives: {
    orderBy: { dateCreation: 'desc' as const },
    take: 1,
    select: { urlPaiement: true },
  },
} satisfies Prisma.PaiementSelect;

@Injectable()
export class CommandeService {
  private readonly logger = new Logger(CommandeService.name);
  private readonly delaiPaiementMs: number;

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificateur: NotificateurService,
    private readonly commission: CommissionService,
    @InjectQueue(QUEUE_COMMANDE) private readonly queue: Queue,
    private readonly config: ConfigService,
    private readonly parametres: ParametresService,
    private readonly fraisLivraison: FraisLivraisonService,
    private readonly missions: MissionsService,
  ) {
    this.delaiPaiementMs =
      config.getOrThrow<number>('commande.delaiPaiementMinutes') * 60_000;
  }

  /** Délai de paiement en minutes (échéance affichée par l'app). */
  get delaiPaiementMinutes(): number {
    return this.delaiPaiementMs / 60_000;
  }

  async passer(utilisateurId: string, dto: PasserCommandeDto) {
    const bareme = await this.fraisLivraison.bareme(dto.zoneId);
    const commande = await this.creerCommande(utilisateurId, dto, bareme);

    // Sans paiement dans le délai : annulation et stock rendu (voir expirer()).
    // jobId déterministe : le module paiement pourra retirer le job une fois payé.
    // Si l'ajout échoue, le balayage périodique prend le relais.
    await this.queue
      .add(
        JOB_COMMANDE.EXPIRATION_PASSAGE,
        { passageCommandeId: commande.passageCommandeId } satisfies JobExpirationPassage,
        {
          delay: this.delaiPaiementMs,
          jobId: `expiration-${commande.passageCommandeId}`,
        },
      )
      .catch((erreur: unknown) =>
        this.logger.error(
          `Job d'expiration non planifié (${commande.passageCommandeId}) : ${String(erreur)}`,
        ),
      );

    void this.notificateur.notifier({
      utilisateurId,
      type: 'COMMANDE',
      titre: 'Commande enregistrée',
      contenu: `Finalisez le paiement dans les ${this.delaiPaiementMs / 60_000} minutes pour confirmer votre commande.`,
      donnees: { commandeId: commande.id },
    });

    return this.obtenir(utilisateurId, commande.id);
  }

  /** Annulation par le client, possible tant que la commande n'est pas payée. */
  async annuler(utilisateurId: string, commandeId: string) {
    const commande = await this.prisma.commande.findFirst({
      where: { id: commandeId, utilisateurId },
      select: { statut: true, passageCommandeId: true },
    });
    if (!commande) throw new NotFoundException('Commande introuvable.');
    if (commande.statut !== 'EN_ATTENTE_PAIEMENT') {
      throw new ConflictException(
        'Cette commande ne peut plus être annulée depuis l’application.',
      );
    }

    const annulee = await this.libererCommande(commande.passageCommandeId, 'ANNULE');
    if (!annulee) {
      throw new ConflictException('Cette commande a déjà été traitée.');
    }
    await this.queue
      .remove(`expiration-${commande.passageCommandeId}`)
      .catch(() => undefined);
    return this.obtenir(utilisateurId, commandeId);
  }

  /** Appelé par le job d'expiration : ne fait rien si la commande a été payée entre-temps. */
  async expirer(passageCommandeId: string): Promise<void> {
    const commande = await this.libererCommande(passageCommandeId, 'EXPIRE');
    if (!commande) return;

    await this.notificateur.notifier({
      utilisateurId: commande.utilisateurId,
      type: 'COMMANDE',
      titre: 'Commande annulée',
      contenu:
        'Le paiement n’a pas été reçu à temps : votre commande a été annulée.',
      donnees: { commandeId: commande.id },
    });
  }

  /**
   * Filet de sécurité (planifié) : expire les commandes non payées dont le
   * délai est dépassé mais dont le job différé n'a pas tourné (Redis vidé,
   * ajout du job en échec…). Le stock réservé est ainsi toujours rendu.
   */
  async expirerEnRetard(): Promise<number> {
    const limite = new Date(Date.now() - this.delaiPaiementMs - MARGE_BALAYAGE_MS);
    const enRetard = await this.prisma.commande.findMany({
      where: { statut: 'EN_ATTENTE_PAIEMENT', dateCreation: { lt: limite } },
      select: { passageCommandeId: true },
      take: LOT_BALAYAGE,
    });
    for (const { passageCommandeId } of enRetard) {
      await this.expirer(passageCommandeId).catch((e: unknown) =>
        this.logger.error(`Expiration ${passageCommandeId} : ${String(e)}`),
      );
    }
    return enRetard.length;
  }

  /**
   * Annule une commande non payée et rend le stock réservé, de façon atomique.
   * Retourne null si la commande n'est plus EN_ATTENTE_PAIEMENT (payée, déjà annulée…).
   */
  private async libererCommande(
    passageCommandeId: string,
    statutPassage: 'EXPIRE' | 'ANNULE',
  ) {
    return this.prisma.$transaction(async (tx) => {
      const commande = await tx.commande.findUnique({
        where: { passageCommandeId },
        select: { id: true, utilisateurId: true },
      });
      if (!commande) return null;

      // Garde atomique : un seul appelant (job, balayage ou client) passe ici.
      const { count } = await tx.commande.updateMany({
        where: { id: commande.id, statut: 'EN_ATTENTE_PAIEMENT' },
        data: { statut: 'ANNULEE' },
      });
      if (count === 0) return null;

      await tx.sousCommande.updateMany({
        where: { commandeId: commande.id },
        data: { statut: 'ANNULEE' },
      });

      const reservations = await tx.reservationStock.findMany({
        where: { passageCommandeId },
        select: { varianteProduitId: true, quantite: true },
      });
      for (const r of reservations) {
        await tx.varianteProduit.update({
          where: { id: r.varianteProduitId },
          data: { stockDisponible: { increment: r.quantite } },
        });
      }
      await tx.reservationStock.deleteMany({ where: { passageCommandeId } });
      await tx.passageCommande.update({
        where: { id: passageCommandeId },
        data: { statut: statutPassage },
      });

      return commande;
    });
  }

  private async creerCommande(utilisateurId: string, dto: PasserCommandeDto, bareme: Bareme) {
    const zone = await this.prisma.zoneLivraison.findUniqueOrThrow({
      where: { id: dto.zoneId },
      select: { nom: true, ville: true },
    });
    return this.prisma.$transaction(async (tx) => {
      const panier = await tx.panier.findFirst({
        where: { utilisateurId, statut: 'ACTIF' },
        select: {
          id: true,
          articles: {
            select: {
              id: true,
              quantite: true,
              varianteProduit: {
                select: {
                  id: true,
                  nom: true,
                  sku: true,
                  attributs: true,
                  prix: true,
                  produit: {
                    select: {
                      id: true,
                      nom: true,
                      prixBase: true,
                      boutique:{
                        select:{
                          vendeur:{
                            select:{
                              id: true,
                              commissionPersonnalisee: true
                            }
                          }
                        }
                      },
                      statut: true,
                    },
                  },
                },
              },
            },
          },
        },
      });
      if (!panier || panier.articles.length === 0)
        throw new BadRequestException('Le panier est vide.');

      // Produits encore en vente, dans une boutique visible.
      const produitIds = [
        ...new Set(panier.articles.map((a) => a.varianteProduit.produit.id)),
      ];
      const enVente = await tx.produit.count({
        where: {
          id: { in: produitIds },
          statut: 'PUBLIE',
          boutique: BOUTIQUE_VISIBLE,
        },
      });
      if (enVente !== produitIds.length) {
        throw new BadRequestException(
          'Un produit du panier n’est plus disponible. Retirez-le pour continuer.',
        );
      }

      // Prix courants (et non ceux enregistrés à l'ajout au panier), en Decimal.
      const prixCourant = new Map(
        panier.articles.map((a) => [
          a.id,
          a.varianteProduit.prix ?? a.varianteProduit.produit.prixBase,
        ]),
      );
      const montant = (articles: typeof panier.articles) =>
        articles.reduce(
          (somme, a) => somme.add(prixCourant.get(a.id)!.mul(a.quantite)),
          new Prisma.Decimal(0),
        );

      const groupes = new Map<string,{
        commission: Prisma.Decimal | null,
        articles: typeof panier.articles
      }>();
      for (const article of panier.articles) {
        const vendeurId = article.varianteProduit.produit.boutique.vendeur.id;
        const commission = article.varianteProduit.produit.boutique.vendeur.commissionPersonnalisee;
        if (vendeurId === utilisateurId)
          throw new BadRequestException(
            'Vous ne pouvez pas commander dans votre propre boutique.',
          );
        const groupe = groupes.get(vendeurId);
        if(groupe)
          groupe.articles.push(article);
        else
          groupes.set(vendeurId,{
            commission,
            articles: [article],
        });
      }

      const total = montant(panier.articles);
      if (total.lte(0)) {
        throw new BadRequestException('Montant de commande invalide.');
      }

      // Frais par boutique : chaque boutique est collectée séparément.
      const fraisParVendeur = new Map(
        [...groupes].map(([vendeurId, g]) => [
          vendeurId,
          fraisBoutique(bareme, g.articles.reduce((n, a) => n + a.quantite, 0)),
        ]),
      );
      const fraisTotal = [...fraisParVendeur.values()].reduce(
        (t, f) => t.add(f),
        new Prisma.Decimal(0),
      );
      const totalAPayer = total.add(fraisTotal);

      const passage = await tx.passageCommande.create({
        data: {
          utilisateurId,
          panierId: panier.id,
          montantTotal: totalAPayer,
          devise: 'XAF',
        },
      });
      const commande = await tx.commande.create({
        data: {
          passageCommandeId: passage.id,
          utilisateurId,
          montantTotal: totalAPayer,
          fraisLivraison: fraisTotal,
          zoneLivraisonId: dto.zoneId,
          creneauLivraison: dto.creneau,
          devise: 'XAF',
          adresseLivraison: {
            create: {
              ville: zone.ville,
              quartier: zone.nom,
              lieu: dto.adresse.lieu,
              indications: dto.adresse.indications || null,
            },
          },
        },
      });

      for (const [vendeurId, groupe] of groupes) {
        const articles = groupe.articles
        const sousTotal = montant(articles);
        const taux = await this.commission.tauxPour(groupe.commission);
        const { tauxCommission, montantCommission, montantNetVendeur } = this.commission.calculer(sousTotal, taux);
        const frais = fraisParVendeur.get(vendeurId)!;
        const sousCommande = await tx.sousCommande.create({
          data: {
            commandeId: commande.id,
            vendeurId,
            sousTotal,
            fraisLivraison: frais,
            tauxCommission,
            montantCommission,
            montantNetVendeur,
            montantTotal: sousTotal.add(frais),
            devise: 'XAF',
          },
        });
        for (const article of articles) {
          const { varianteProduit: variante } = article;
          const reserve = await tx.varianteProduit.updateMany({
            where: {
              id: variante.id,
              stockDisponible: { gte: article.quantite },
            },
            data: { stockDisponible: { decrement: article.quantite } },
          });
          if (reserve.count !== 1)
            throw new BadRequestException(
              `Stock insuffisant pour ${variante.produit.nom} (${variante.nom}).`,
            );
          await tx.reservationStock.create({
            data: {
              varianteProduitId: variante.id,
              quantite: article.quantite,
              expireA: new Date(Date.now() + this.delaiPaiementMs),
              passageCommandeId: passage.id,
            },
          });
          await tx.ligneSousCommande.create({
            data: {
              articleCommandeId: sousCommande.id,
              produitId: variante.produit.id,
              varianteProduitId: variante.id,
              produitSnapshot: {
                id: variante.produit.id,
                nom: variante.produit.nom,
                prixBase: variante.produit.prixBase.toString(),
              },
              varianteSnapshot: {
                id: variante.id,
                nom: variante.nom,
                sku: variante.sku,
                attributs: variante.attributs as Prisma.InputJsonValue,
              },
              nomProduitSnapshot: variante.produit.nom,
              quantite: article.quantite,
              prixUnitaire: prixCourant.get(article.id)!,
            },
          });
        }
      }
      await tx.articlePanier.deleteMany({ where: { panierId: panier.id } });
      await tx.panier.update({
        where: { id: panier.id },
        data: { statut: 'CONVERTI' },
      });
      return { id: commande.id, passageCommandeId: passage.id };
    });
  }

  async lister(utilisateurId: string, page: number, limite: number) {
    const where = { utilisateurId };
    const [commandes, total] = await this.prisma.$transaction([
      this.prisma.commande.findMany({
        where,
        orderBy: { dateCreation: 'desc' },
        skip: (page - 1) * limite,
        take: limite,
        select: commandeSelect,
      }),
      this.prisma.commande.count({ where }),
    ]);
    return {
      donnees: commandes.map((c) => this.presenter(c)),
      pagination: { total, page, limite, pages: Math.ceil(total / limite) },
    };
  }

  /** Détail avec le dernier paiement et l'échéance de paiement. */
  async obtenir(utilisateurId: string, id: string) {
    const commande = await this.prisma.commande.findFirst({
      where: { id, utilisateurId },
      select: commandeSelect,
    });
    if (!commande) throw new NotFoundException('Commande introuvable.');
    const paiement = await this.prisma.paiement.findFirst({
      where: { passageCommandeId: commande.passageCommandeId },
      orderBy: { dateCreation: 'desc' },
      select: paiementSelect,
    });
    return {
      ...this.presenter(commande),
      echeancePaiement: new Date(commande.dateCreation.getTime() + this.delaiPaiementMs),
      paiement: paiement && this.presenterPaiement(paiement),
      livraison: await this.missions.suivi(commande.id),
    };
  }

  // ── Paiement reçu ─────────────────────────────────────────────────────────

  /**
   * Appelé par le module paiement quand un paiement aboutit. Atomique et
   * idempotent : la commande passe une seule fois de EN_ATTENTE_PAIEMENT à
   * NOUVELLE, le stock réservé devient définitif, l'argent de chaque vendeur
   * est mis en séquestre et le vendeur a un délai pour confirmer.
   *
   * Renvoie `false` si la commande n'attendait plus de paiement (déjà payée,
   * ou annulée : le paiement doit alors être remboursé par le support).
   */
  async marquerPayee(passageCommandeId: string, paiementId: string): Promise<boolean> {
    const heures = await this.parametres.lire('commande.delai_confirmation_heures');
    const limite = new Date(Date.now() + heures * 3_600_000);

    const commande = await this.prisma.$transaction(async (tx) => {
      const commande = await tx.commande.findUnique({
        where: { passageCommandeId },
        select: { id: true, utilisateurId: true, montantTotal: true },
      });
      if (!commande) return null;

      const { count } = await tx.commande.updateMany({
        where: { id: commande.id, statut: 'EN_ATTENTE_PAIEMENT' },
        data: { statut: 'NOUVELLE' },
      });
      if (count === 0) return null;

      await tx.sousCommande.updateMany({
        where: { commandeId: commande.id },
        data: { statut: 'NOUVELLE', dateLimiteConfirmation: limite },
      });
      await tx.passageCommande.update({
        where: { id: passageCommandeId },
        data: { statut: 'COMPLETE' },
      });
      // Le stock a déjà été décrémenté à la commande : la réservation tombe.
      await tx.reservationStock.deleteMany({ where: { passageCommandeId } });
      await tx.allocationPaiement.create({
        data: { paiementId, commandeId: commande.id, montant: commande.montantTotal },
      });

      const sousCommandes = await tx.sousCommande.findMany({
        where: { commandeId: commande.id },
        select: {
          id: true,
          vendeurId: true,
          montantNetVendeur: true,
          montantCommission: true,
          fraisLivraison: true,
        },
      });
      for (const sc of sousCommandes) {
        await tx.sequestre.create({
          data: { sousCommandeId: sc.id, montant: sc.montantNetVendeur, statut: 'BLOQUE' },
        });
      }
      await enregistrerOperation(
        tx,
        operationPaiement(
          commande.id,
          paiementId,
          sousCommandes.map((sc) => ({
            net: Number(sc.montantNetVendeur),
            commission: Number(sc.montantCommission),
            frais: Number(sc.fraisLivraison),
          })),
        ),
      );
      return { ...commande, sousCommandes };
    });

    if (!commande) return false;

    await this.queue.remove(`expiration-${passageCommandeId}`).catch(() => undefined);
    void this.notificateur.notifier({
      utilisateurId: commande.utilisateurId,
      type: 'COMMANDE',
      titre: 'Paiement reçu',
      contenu: 'Ta commande est confirmée. Les vendeurs préparent tes articles.',
      donnees: { commandeId: commande.id },
    });
    for (const sc of commande.sousCommandes) {
      void this.notificateur.notifier({
        utilisateurId: sc.vendeurId,
        type: 'COMMANDE',
        titre: 'Nouvelle commande à confirmer',
        contenu: `Une commande payée t'attend. Confirme-la avant ${heures} h.`,
        donnees: { sousCommandeId: sc.id },
      });
    }
    return true;
  }

  // ── Côté vendeur ──────────────────────────────────────────────────────────

  /** Ventes payées de la boutique (les commandes non payées n'apparaissent pas). */
  async listerVentes(
    vendeurId: string,
    page: number,
    limite: number,
    statut?: StatutCommande,
  ) {
    const where = {
      vendeurId,
      commande: { statut: { not: 'EN_ATTENTE_PAIEMENT' as const } },
      ...(statut && { statut }),
    } satisfies Prisma.SousCommandeWhereInput;
    const [ventes, total] = await this.prisma.$transaction([
      this.prisma.sousCommande.findMany({
        where,
        orderBy: { dateCreation: 'desc' },
        skip: (page - 1) * limite,
        take: limite,
        select: this.venteSelect,
      }),
      this.prisma.sousCommande.count({ where }),
    ]);
    return {
      donnees: ventes.map((v) => this.presenterVente(v)),
      pagination: { total, page, limite, pages: Math.ceil(total / limite) },
    };
  }

  async obtenirVente(vendeurId: string, sousCommandeId: string) {
    const vente = await this.prisma.sousCommande.findFirst({
      where: {
        id: sousCommandeId,
        vendeurId,
        commande: { statut: { not: 'EN_ATTENTE_PAIEMENT' } },
      },
      select: this.venteSelect,
    });
    if (!vente) throw new NotFoundException('Commande introuvable.');
    return this.presenterVente(vente);
  }

  /** Le vendeur accepte la commande payée : il prépare les articles. */
  async confirmerVente(vendeurId: string, sousCommandeId: string) {
    const vente = await this.prisma.sousCommande.findFirst({
      where: { id: sousCommandeId, vendeurId },
      select: { commandeId: true, dateLimiteConfirmation: true, commande: { select: { utilisateurId: true } } },
    });
    if (!vente) throw new NotFoundException('Commande introuvable.');
    if (vente.dateLimiteConfirmation && vente.dateLimiteConfirmation < new Date()) {
      throw new ConflictException('Le délai de confirmation est dépassé.');
    }

    await this.prisma.$transaction(async (tx) => {
      const { count } = await tx.sousCommande.updateMany({
        where: { id: sousCommandeId, statut: 'NOUVELLE' },
        data: { statut: 'EN_COURS', dateConfirmation: new Date() },
      });
      if (count === 0) {
        throw new ConflictException('Cette commande a déjà été traitée.');
      }
      // Mission de la commande et étiquettes QR des articles de cette vente.
      await preparerLivraison(tx, vente.commandeId, sousCommandeId);
      // La commande passe EN_COURS dès qu'il ne reste plus de vente à confirmer.
      const enAttente = await tx.sousCommande.count({
        where: { commandeId: vente.commandeId, statut: 'NOUVELLE' },
      });
      if (enAttente === 0) {
        await tx.commande.updateMany({
          where: { id: vente.commandeId, statut: 'NOUVELLE' },
          data: { statut: 'EN_COURS' },
        });
      }
    });

    void this.notificateur.notifier({
      utilisateurId: vente.commande.utilisateurId,
      type: 'COMMANDE',
      titre: 'Commande confirmée par le vendeur',
      contenu: 'Le vendeur prépare tes articles pour la collecte.',
      donnees: { commandeId: vente.commandeId },
    });
    return this.obtenirVente(vendeurId, sousCommandeId);
  }

  /** Le vendeur refuse : stock rendu, client remboursé de cette partie. */
  async refuserVente(vendeurId: string, sousCommandeId: string, motif: string) {
    const vente = await this.prisma.sousCommande.findFirst({
      where: { id: sousCommandeId, vendeurId },
      select: { id: true },
    });
    if (!vente) throw new NotFoundException('Commande introuvable.');
    const refusee = await this.annulerVente(sousCommandeId, motif);
    if (!refusee) throw new ConflictException('Cette commande a déjà été traitée.');
    return this.obtenirVente(vendeurId, sousCommandeId);
  }

  /**
   * Libère l'argent des ventes livrées dont le délai de séquestre est passé,
   * sans litige ouvert. Le versement au vendeur suit (lots admin en V1).
   */
  async libererSequestresEchus(): Promise<number> {
    const echus = await this.prisma.sequestre.findMany({
      where: {
        statut: 'BLOQUE',
        dateLiberationPrevue: { lte: new Date() },
        sousCommande: {
          statut: 'LIVREE',
          litiges: { none: { statut: { in: LITIGES_OUVERTS } } },
        },
      },
      select: { id: true, montant: true, sousCommande: { select: { id: true, vendeurId: true, montantCommission: true } } },
      take: LOT_BALAYAGE,
    });
    let liberes = 0;
    for (const s of echus) {
      const libere = await this.prisma.$transaction(async (tx) => {
        const { count } = await tx.sequestre.updateMany({
          where: { id: s.id, statut: 'BLOQUE' },
          data: { statut: 'LIBERE', dateLiberation: new Date() },
        });
        if (count === 0) return false;
        await enregistrerOperation(
          tx,
          operationLiberation(
            s.sousCommande.id,
            Number(s.montant),
            Number(s.sousCommande.montantCommission),
          ),
        );
        return true;
      });
      if (!libere) continue;
      liberes++;
      void this.notificateur.notifier({
        utilisateurId: s.sousCommande.vendeurId,
        type: 'COMMANDE',
        titre: 'Argent disponible',
        contenu: `${Number(s.montant)} FCFA d'une vente livrée sont maintenant disponibles.`,
        donnees: { sousCommandeId: s.sousCommande.id },
      });
    }
    return liberes;
  }

  /** Filet du balayage : refuse les ventes non confirmées dans le délai. */
  async refuserConfirmationsEnRetard(): Promise<number> {
    const enRetard = await this.prisma.sousCommande.findMany({
      where: { statut: 'NOUVELLE', dateLimiteConfirmation: { lt: new Date() } },
      select: { id: true },
      take: LOT_BALAYAGE,
    });
    for (const { id } of enRetard) {
      await this.annulerVente(id, 'Non confirmée par le vendeur dans le délai.').catch(
        (e: unknown) => this.logger.error(`Refus automatique ${id} : ${String(e)}`),
      );
    }
    return enRetard.length;
  }

  /**
   * Annule une vente payée encore NOUVELLE : stock rendu, séquestre marqué
   * remboursé et remboursement du client (articles + frais de livraison de
   * cette boutique) enregistré pour exécution. Renvoie `false` si la vente
   * n'était plus NOUVELLE.
   */
  private async annulerVente(sousCommandeId: string, motif: string): Promise<boolean> {
    const resultat = await this.prisma.$transaction(async (tx) => {
      const { count } = await tx.sousCommande.updateMany({
        where: { id: sousCommandeId, statut: 'NOUVELLE' },
        data: { statut: 'ANNULEE', motifRefus: motif },
      });
      if (count === 0) return null;

      const vente = await tx.sousCommande.findUniqueOrThrow({
        where: { id: sousCommandeId },
        select: {
          commandeId: true,
          montantTotal: true,
          montantNetVendeur: true,
          montantCommission: true,
          fraisLivraison: true,
          commande: { select: { utilisateurId: true } },
          lignes: { select: { varianteProduitId: true, quantite: true } },
        },
      });
      for (const l of vente.lignes) {
        if (!l.varianteProduitId) continue;
        await tx.varianteProduit.updateMany({
          where: { id: l.varianteProduitId },
          data: { stockDisponible: { increment: l.quantite } },
        });
      }
      await tx.sequestre.updateMany({
        where: { sousCommandeId, statut: 'BLOQUE' },
        data: { statut: 'REMBOURSE', motif },
      });
      await tx.remboursement.create({
        data: { sousCommandeId, montant: vente.montantTotal, type: 'TOTAL' },
      });
      await enregistrerOperation(
        tx,
        operationAnnulationVente(sousCommandeId, {
          net: Number(vente.montantNetVendeur),
          commission: Number(vente.montantCommission),
          frais: Number(vente.fraisLivraison),
        }),
      );
      const restantes = await tx.sousCommande.count({
        where: { commandeId: vente.commandeId, statut: { not: 'ANNULEE' } },
      });
      if (restantes === 0) {
        await tx.commande.update({
          where: { id: vente.commandeId },
          data: { statut: 'ANNULEE' },
        });
      } else {
        // Les autres boutiques ont peut-être toutes confirmé.
        const nouvelles = await tx.sousCommande.count({
          where: { commandeId: vente.commandeId, statut: 'NOUVELLE' },
        });
        if (nouvelles === 0) {
          await tx.commande.updateMany({
            where: { id: vente.commandeId, statut: 'NOUVELLE' },
            data: { statut: 'EN_COURS' },
          });
        }
      }
      return vente;
    });
    if (!resultat) return false;

    void this.notificateur.notifier({
      utilisateurId: resultat.commande.utilisateurId,
      type: 'COMMANDE',
      titre: 'Une boutique n’a pas pu honorer ta commande',
      contenu: `Tu seras remboursé de ${Number(resultat.montantTotal)} FCFA sur ton compte Mobile Money.`,
      donnees: { commandeId: resultat.commandeId },
    });
    return true;
  }

  /**
   * « Mon argent » (lecture) : montants en séquestre, libérés et remboursés,
   * net de la commission, avec les 50 derniers mouvements.
   */
  async argentVendeur(vendeurId: string) {
    const sequestres = await this.prisma.sequestre.findMany({
      where: { sousCommande: { vendeurId } },
      orderBy: { dateBlocage: 'desc' },
      select: {
        montant: true,
        statut: true,
        dateBlocage: true,
        dateLiberation: true,
        dateLiberationPrevue: true,
        versements: { where: { statut: 'EFFECTUE' }, select: { dateExecution: true } },
        sousCommande: {
          select: {
            id: true,
            commandeId: true,
            sousTotal: true,
            montantCommission: true,
            statut: true,
          },
        },
      },
    });
    const somme = (statut: string) =>
      sequestres
        .filter((s) => s.statut === statut)
        .reduce((t, s) => t + Number(s.montant), 0);
    const verse = sequestres
      .filter((s) => s.versements.length > 0)
      .reduce((t, s) => t + Number(s.montant), 0);
    return {
      devise: 'XAF',
      enSequestre: somme('BLOQUE'),
      // Libéré et pas encore versé sur le compte Mobile Money.
      libere: somme('LIBERE') - verse,
      verse,
      rembourse: somme('REMBOURSE'),
      commissionTotale: sequestres
        .filter((s) => s.statut !== 'REMBOURSE')
        .reduce((t, s) => t + Number(s.sousCommande.montantCommission), 0),
      mouvements: sequestres.slice(0, 50).map((s) => ({
        sousCommandeId: s.sousCommande.id,
        commandeId: s.sousCommande.commandeId,
        statut: s.statut,
        statutVente: s.sousCommande.statut,
        montantNet: Number(s.montant),
        sousTotal: Number(s.sousCommande.sousTotal),
        commission: Number(s.sousCommande.montantCommission),
        date: s.dateBlocage,
        dateLiberation: s.dateLiberation ?? s.dateLiberationPrevue,
        dateVersement: s.versements[0]?.dateExecution ?? null,
      })),
    };
  }

  private readonly venteSelect = {
    id: true,
    commandeId: true,
    statut: true,
    sousTotal: true,
    fraisLivraison: true,
    montantTotal: true,
    tauxCommission: true,
    montantCommission: true,
    montantNetVendeur: true,
    devise: true,
    dateCreation: true,
    dateLimiteConfirmation: true,
    dateConfirmation: true,
    motifRefus: true,
    commande: {
      select: {
        creneauLivraison: true,
        utilisateur: { select: { id: true, prenom: true, nom: true, pseudo: true } },
        adresseLivraison: { select: { ville: true, quartier: true } },
      },
    },
    lignes: { select: ligneSelect },
  } satisfies Prisma.SousCommandeSelect;

  private presenterVente(
    v: Prisma.SousCommandeGetPayload<{ select: CommandeService['venteSelect'] }>,
  ) {
    const { commande, ...vente } = v;
    return {
      ...vente,
      sousTotal: Number(vente.sousTotal),
      fraisLivraison: Number(vente.fraisLivraison),
      montantTotal: Number(vente.montantTotal),
      tauxCommission: Number(vente.tauxCommission),
      montantCommission: Number(vente.montantCommission),
      montantNetVendeur: Number(vente.montantNetVendeur),
      client: commande.utilisateur,
      creneauLivraison: commande.creneauLivraison,
      // Le quartier suffit au vendeur : la remise se fait par le livreur.
      quartier: commande.adresseLivraison?.quartier ?? null,
      lignes: vente.lignes.map((l) => ({ ...l, prixUnitaire: Number(l.prixUnitaire) })),
    };
  }

  private presenterPaiement(p: Prisma.PaiementGetPayload<{ select: typeof paiementSelect }>) {
    const { tentatives, ...paiement } = p;
    return {
      ...paiement,
      montant: Number(paiement.montant),
      urlPaiement: tentatives[0]?.urlPaiement ?? null,
    };
  }

  private presenter(
    c: Prisma.CommandeGetPayload<{ select: typeof commandeSelect }>,
  ) {
    const { passageCommandeId: _passage, ...commande } = c;
    return {
      ...commande,
      montantTotal: Number(c.montantTotal),
      fraisLivraison: Number(c.fraisLivraison),
      sousCommandes: c.sousCommandes.map(({ vendeur, litiges, ...sc }) => ({
        ...sc,
        probleme: litiges[0] ?? null,
        boutiqueNom: vendeur.boutique?.nom ?? null,
        sousTotal: Number(sc.sousTotal),
        fraisLivraison: Number(sc.fraisLivraison),
        montantTotal: Number(sc.montantTotal),
        lignes: sc.lignes.map((l) => ({ ...l, prixUnitaire: Number(l.prixUnitaire) })),
      })),
    };
  }
}
