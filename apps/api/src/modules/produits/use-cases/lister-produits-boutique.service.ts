import { Inject, Injectable } from '@nestjs/common';
import { PrismaService } from '../../../infrastructure/database/prisma.service.js';
import {
  STOCKAGE_PROVIDER,
  type StockageProvider,
} from '../../../infrastructure/stockage/stockage-provider.contract.js';

/** Largeur des vignettes de la liste « Mes produits ». */
const LARGEUR_VIGNETTE = 200;

@Injectable()
export class ListerProduitsBoutiqueService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(STOCKAGE_PROVIDER)
    private readonly stockage: StockageProvider,
  ) {}

  /**
   * Produits de la boutique, tous statuts confondus, les plus récents
   * d'abord. Chaque produit porte le stock total de ses variantes, leur
   * nombre et la vignette de sa première image (ou `null`).
   */
  async executer(boutiqueId: string) {
    const produits = await this.prisma.produit.findMany({
      where: { boutiqueId },
      select: {
        id: true,
        nom: true,
        statut: true,
        prixBase: true,
        boutiqueId: true,
        categorieId: true,
        dateCreation: true,
        dateModification: true,
        variantes: { select: { stockDisponible: true } },
        medias: {
          where: { media: { typeMedia: 'IMAGE' } },
          orderBy: { ordre: 'asc' },
          take: 1,
          select: { media: { select: { cleStockage: true } } },
        },
      },
      orderBy: { dateCreation: 'desc' },
    });

    return produits.map(({ variantes, medias, ...produit }) => ({
      ...produit,
      nombreVariantes: variantes.length,
      stockTotal: variantes.reduce((total, v) => total + v.stockDisponible, 0),
      vignetteUrl: medias[0]
        ? this.stockage.urlPublique(medias[0].media.cleStockage, {
            largeur: LARGEUR_VIGNETTE,
          })
        : null,
    }));
  }
}
