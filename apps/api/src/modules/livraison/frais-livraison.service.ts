import { BadRequestException, Injectable } from '@nestjs/common';

import { Prisma } from '@dropp/database';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { ParametresService } from '../parametres/parametres.service.js';

/** Barème appliqué à une commande (lu une fois, puis réutilisé par boutique). */
export type Bareme = {
  base: Prisma.Decimal;
  parArticle: Prisma.Decimal;
  supplementZone: Prisma.Decimal;
};

/**
 * Frais d'une boutique : base + supplément de zone + supplément par article
 * au-delà du premier. Chaque boutique est collectée séparément, d'où des frais
 * par boutique (exemple maquette : 1 500 + 1 000 = 2 500 FCFA).
 */
export function fraisBoutique(bareme: Bareme, nombreArticles: number): Prisma.Decimal {
  const supplementaires = Math.max(0, nombreArticles - 1);
  return bareme.base
    .add(bareme.supplementZone)
    .add(bareme.parArticle.mul(supplementaires));
}

@Injectable()
export class FraisLivraisonService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly parametres: ParametresService,
  ) {}

  /** Zones actives, dans l'ordre d'affichage. */
  async zones() {
    const zones = await this.prisma.zoneLivraison.findMany({
      where: { actif: true },
      orderBy: [{ ordre: 'asc' }, { nom: 'asc' }],
      select: { id: true, nom: true, ville: true, supplement: true },
    });
    return zones.map((z) => ({ ...z, supplement: Number(z.supplement) }));
  }

  /** Barème pour une zone active ; 400 si la zone est inconnue ou fermée. */
  async bareme(zoneId: string): Promise<Bareme> {
    const zone = await this.prisma.zoneLivraison.findFirst({
      where: { id: zoneId, actif: true },
      select: { supplement: true },
    });
    if (!zone) throw new BadRequestException('Zone de livraison inconnue.');
    const [base, parArticle] = await Promise.all([
      this.parametres.lire('livraison.frais_base'),
      this.parametres.lire('livraison.frais_par_article'),
    ]);
    return {
      base: new Prisma.Decimal(base),
      parArticle: new Prisma.Decimal(parArticle),
      supplementZone: zone.supplement,
    };
  }

  /**
   * Estimation pour le panier actif : frais par boutique et total, avec le
   * même calcul que la commande (le total affiché = le total facturé).
   */
  async estimer(utilisateurId: string, zoneId: string) {
    const bareme = await this.bareme(zoneId);
    const articles = await this.prisma.articlePanier.findMany({
      where: { panier: { utilisateurId, statut: 'ACTIF' } },
      select: {
        quantite: true,
        varianteProduit: {
          select: {
            prix: true,
            produit: {
              select: { prixBase: true, boutiqueId: true, boutique: { select: { nom: true } } },
            },
          },
        },
      },
    });

    const boutiques = new Map<
      string,
      { boutiqueId: string; boutiqueNom: string; nombreArticles: number; sousTotal: Prisma.Decimal }
    >();
    for (const a of articles) {
      const { produit } = a.varianteProduit;
      const prix = a.varianteProduit.prix ?? produit.prixBase;
      const b = boutiques.get(produit.boutiqueId) ?? {
        boutiqueId: produit.boutiqueId,
        boutiqueNom: produit.boutique.nom,
        nombreArticles: 0,
        sousTotal: new Prisma.Decimal(0),
      };
      b.nombreArticles += a.quantite;
      b.sousTotal = b.sousTotal.add(prix.mul(a.quantite));
      boutiques.set(produit.boutiqueId, b);
    }

    const lignes = [...boutiques.values()].map((b) => {
      const frais = fraisBoutique(bareme, b.nombreArticles);
      return {
        boutiqueId: b.boutiqueId,
        boutiqueNom: b.boutiqueNom,
        nombreArticles: b.nombreArticles,
        sousTotal: Number(b.sousTotal),
        fraisLivraison: Number(frais),
      };
    });
    const sousTotal = lignes.reduce((t, l) => t + l.sousTotal, 0);
    const fraisLivraison = lignes.reduce((t, l) => t + l.fraisLivraison, 0);
    return {
      zoneId,
      boutiques: lignes,
      sousTotal,
      fraisLivraison,
      total: sousTotal + fraisLivraison,
      devise: 'XAF',
    };
  }
}
