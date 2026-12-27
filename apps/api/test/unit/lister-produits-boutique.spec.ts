import type { PrismaService } from '../../src/infrastructure/database/prisma.service.js';
import type { StockageProvider } from '../../src/infrastructure/stockage/stockage-provider.contract.js';
import { ListerProduitsBoutiqueService } from '../../src/modules/produits/use-cases/lister-produits-boutique.service.js';

describe('ListerProduitsBoutiqueService', () => {
  const stockage = {
    urlPublique: (cle: string, options?: { largeur?: number }) =>
      `https://medias.test/${cle}?l=${options?.largeur ?? ''}`,
  } as unknown as StockageProvider;

  function service(produits: unknown[]) {
    const appels: unknown[] = [];
    const prisma = {
      produit: {
        findMany: async (args: unknown) => {
          appels.push(args);
          return produits;
        },
      },
    } as unknown as PrismaService;
    return { service: new ListerProduitsBoutiqueService(prisma, stockage), appels };
  }

  it('ajoute stock total, nombre de variantes et vignette', async () => {
    const { service: s, appels } = service([
      {
        id: 'p1',
        nom: 'Robe',
        statut: 'PUBLIE',
        variantes: [{ stockDisponible: 2 }, { stockDisponible: 3 }],
        medias: [{ media: { cleStockage: 'boutiques/b/produits/p1/images/a.jpg' } }],
      },
    ]);

    const [produit] = await s.executer('b');

    expect(produit).toMatchObject({
      id: 'p1',
      nom: 'Robe',
      stockTotal: 5,
      nombreVariantes: 2,
      vignetteUrl: 'https://medias.test/boutiques/b/produits/p1/images/a.jpg?l=200',
    });
    expect(produit).not.toHaveProperty('variantes');
    expect(produit).not.toHaveProperty('medias');
    expect(appels[0]).toMatchObject({ where: { boutiqueId: 'b' } });
  });

  it('sans variante ni image : stock 0 et pas de vignette', async () => {
    const { service: s } = service([
      { id: 'p2', nom: 'Sac', statut: 'BROUILLON', variantes: [], medias: [] },
    ]);

    const [produit] = await s.executer('b');

    expect(produit).toMatchObject({ stockTotal: 0, nombreVariantes: 0, vignetteUrl: null });
  });
});
