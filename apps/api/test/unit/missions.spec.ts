import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
} from '@nestjs/common';

import type { PrismaService } from '../../src/infrastructure/database/prisma.service.js';
import {
  normaliserCodeEtiquette,
  nouveauCodeEtiquette,
  nouveauCodeRemise,
} from '../../src/modules/livraison/missions/etiquettes.js';
import {
  ESSAIS_CODE_MAX,
  MissionsService,
} from '../../src/modules/livraison/missions/missions.service.js';
import type { NotificateurService } from '../../src/modules/notifications/notificateur.service.js';
import type { ParametresService } from '../../src/modules/parametres/parametres.service.js';

const notificateur = { notifier: async () => undefined } as unknown as NotificateurService;
const parametres = {
  lire: async (cle: string) => (cle === 'livraison.part_livreur' ? 0.75 : 2),
} as unknown as ParametresService;

describe('codes de livraison', () => {
  it('étiquette : DRP- et 6 caractères sans ambiguïté', () => {
    for (let i = 0; i < 200; i++) {
      expect(nouveauCodeEtiquette()).toMatch(/^DRP-[2-9A-HJKMNP-Z]{6}$/);
    }
  });

  it('code de remise : 4 chiffres', () => {
    for (let i = 0; i < 200; i++) expect(nouveauCodeRemise()).toMatch(/^\d{4}$/);
  });

  it('la saisie manuelle est normalisée', () => {
    expect(normaliserCodeEtiquette('drp xk3 9pq')).toBe('DRP-XK39PQ');
    expect(normaliserCodeEtiquette('XK39PQ')).toBe('DRP-XK39PQ');
    expect(normaliserCodeEtiquette('DRP-XK39PQ')).toBe('DRP-XK39PQ');
  });
});

describe('MissionsService.scanner', () => {
  function service(etiquette: Record<string, unknown>, options: { retard?: number } = {}) {
    const scans: string[] = [];
    const mises: unknown[] = [];
    const tx = {
      etiquetteColis: {
        findUnique: async () => ({
          id: 'e1',
          code: 'DRP-AAAAAA',
          statut: 'A_COLLECTER',
          sousCommandeId: 'sc1',
          missionId: 'm1',
          ligne: { nomProduitSnapshot: 'Robe', quantite: 1, varianteSnapshot: null },
          mission: { livreurId: 'l1', statut: 'ATTRIBUEE', commandeId: 'c1' },
          sousCommande: { statut: 'EN_COURS' },
          ...etiquette,
        }),
        updateMany: async (args: unknown) => {
          mises.push(args);
          return { count: 1 };
        },
        count: async () => options.retard ?? 0,
        findMany: async () => [{ statut: 'COLLECTE' }],
      },
      scanColis: {
        create: async ({ data }: { data: { etape: string } }) => {
          scans.push(data.etape);
          return {};
        },
      },
      sousCommande: { count: async () => 0, updateMany: async () => ({ count: 1 }) },
      commande: { updateMany: async () => ({ count: 1 }) },
      mission: { updateMany: async () => ({ count: 1 }) },
    };
    const prisma = {
      $transaction: async (fn: (t: typeof tx) => Promise<unknown>) => fn(tx),
      mission: { findUniqueOrThrow: async () => ({ id: 'm1', statut: 'EN_COLLECTE' }) },
    } as unknown as PrismaService;
    return { s: new MissionsService(prisma, notificateur, parametres), scans, mises };
  }

  it('la collecte fait avancer le colis et garde une trace du scan', async () => {
    const { s, scans } = service({});
    const r = await s.scanner('l1', 'drp-aaaaaa', 'COLLECTE');
    expect(r.deja).toBe(false);
    expect(r.etiquette.statut).toBe('COLLECTE');
    expect(scans).toEqual(['COLLECTE']);
  });

  it('rejouer le même scan est sans effet', async () => {
    const { s, scans } = service({ statut: 'COLLECTE' });
    const r = await s.scanner('l1', 'DRP-AAAAAA', 'COLLECTE');
    expect(r.deja).toBe(true);
    expect(scans).toEqual([]);
  });

  it('sauter le hub est refusé', async () => {
    const { s } = service({ statut: 'COLLECTE' });
    await expect(s.scanner('l1', 'DRP-AAAAAA', 'REMISE')).rejects.toBeInstanceOf(ConflictException);
  });

  it('le colis d’un autre livreur est refusé', async () => {
    const { s } = service({});
    await expect(s.scanner('l2', 'DRP-AAAAAA', 'COLLECTE')).rejects.toBeInstanceOf(
      ForbiddenException,
    );
  });

  it('un colis d’une vente annulée ne se collecte pas', async () => {
    const { s } = service({ sousCommande: { statut: 'ANNULEE' } });
    await expect(s.scanner('l1', 'DRP-AAAAAA', 'COLLECTE')).rejects.toBeInstanceOf(
      ConflictException,
    );
  });

  it('pas de remise tant qu’un colis n’est pas passé au hub', async () => {
    const { s } = service({ statut: 'AU_HUB' }, { retard: 1 });
    await expect(s.scanner('l1', 'DRP-AAAAAA', 'REMISE')).rejects.toBeInstanceOf(
      ConflictException,
    );
  });
});

describe('MissionsService.remettre', () => {
  function service(tentativesCode: number) {
    let essais = tentativesCode;
    const prisma = {
      mission: {
        findFirst: async () => ({
          id: 'm1',
          statut: 'EN_REMISE',
          codeRemise: '4821',
          tentativesCode: essais,
          commandeId: 'c1',
        }),
        update: async () => ({ tentativesCode: ++essais }),
      },
      etiquetteColis: { count: async () => 0 },
    } as unknown as PrismaService;
    return { s: new MissionsService(prisma, notificateur, parametres), essais: () => essais };
  }

  it('un mauvais code est compté', async () => {
    const { s, essais } = service(0);
    await expect(s.remettre('l1', 'm1', '0000')).rejects.toBeInstanceOf(BadRequestException);
    expect(essais()).toBe(1);
  });

  it('après trop d’essais, la remise est bloquée même avec le bon code', async () => {
    const { s } = service(ESSAIS_CODE_MAX);
    await expect(s.remettre('l1', 'm1', '4821')).rejects.toBeInstanceOf(ConflictException);
  });
});
