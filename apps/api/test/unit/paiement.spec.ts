import { createHmac } from 'node:crypto';

import { Prisma } from '@dropp/database';

import { fraisBoutique } from '../../src/modules/livraison/frais-livraison.service.js';
import { normaliserTelephoneCm, TELEPHONE_CM } from '../../src/modules/paiements/dto/paiement.dto.js';
import { SaspayDriver } from '../../src/modules/paiements/drivers/saspay.driver.js';
import {
  DELAI_SIMULATION_MS,
  SimulateurDriver,
} from '../../src/modules/paiements/drivers/simulateur.driver.js';
import { PaiementsService } from '../../src/modules/paiements/paiements.service.js';
import type { VersementsService } from '../../src/modules/paiements/versements/versements.service.js';
import type { PrismaService } from '../../src/infrastructure/database/prisma.service.js';
import type { CommandeService } from '../../src/modules/commandes/commande.service.js';

const D = (n: number) => new Prisma.Decimal(n);

describe('fraisBoutique', () => {
  const bareme = { base: D(1000), parArticle: D(250), supplementZone: D(500) };

  it('base + zone pour un article', () => {
    expect(Number(fraisBoutique(bareme, 1))).toBe(1500);
  });

  it('ajoute le supplément par article au-delà du premier', () => {
    expect(Number(fraisBoutique(bareme, 3))).toBe(2000);
  });

  it('zone sans supplément : la base seule', () => {
    expect(Number(fraisBoutique({ ...bareme, supplementZone: D(0) }, 1))).toBe(1000);
  });
});

describe('normaliserTelephoneCm', () => {
  it.each(['690123456', '6 90 12 34 56', '237690123456', '00237690123456', '+237690123456'])(
    '%s → +237690123456',
    (brut) => {
      expect(normaliserTelephoneCm(brut)).toBe('+237690123456');
    },
  );

  it('refuse un fixe ou un numéro incomplet', () => {
    expect(TELEPHONE_CM.test(String(normaliserTelephoneCm('233421234')))).toBe(false);
    expect(TELEPHONE_CM.test(String(normaliserTelephoneCm('69012345')))).toBe(false);
  });
});

describe('SimulateurDriver', () => {
  const demande = (telephone: string) => ({
    paiementId: 'p1',
    montant: 2500,
    moyen: 'MOBILE_MONEY_MTN' as const,
    telephone,
    description: 'test',
    client: { prenom: 'A', nom: 'B' },
  });

  it('reste en attente puis réussit', async () => {
    let t = 1_000_000;
    const driver = new SimulateurDriver(() => t);
    const { referenceFournisseur, etat } = await driver.initier(demande('+237690123456'));
    expect(etat).toBe('EN_ATTENTE');
    expect(await driver.verifier(referenceFournisseur)).toBe('EN_ATTENTE');
    t += DELAI_SIMULATION_MS;
    expect(await driver.verifier(referenceFournisseur)).toBe('SUCCES');
  });

  it('un numéro finissant par 000 échoue', async () => {
    let t = 0;
    const driver = new SimulateurDriver(() => t);
    const { referenceFournisseur } = await driver.initier(demande('+237690123000'));
    t += DELAI_SIMULATION_MS;
    expect(await driver.verifier(referenceFournisseur)).toBe('ECHOUE');
  });
});

describe('SaspayDriver', () => {
  const config = {
    urlApi: 'https://sandbox-api.saspay.me/api/v1/',
    cleApi: 'sk_test_abc',
    secretWebhook: 'secret-de-signature',
    reseauMtn: 'mtn_cm',
    reseauOrange: 'orange_cm',
  };
  const maintenant = 1_800_000_000;
  const driver = new SaspayDriver(config, () => maintenant);

  const signer = (corps: string, ts = maintenant, secret = config.secretWebhook) => ({
    'x-webhook-timestamp': String(ts),
    'x-webhook-signature': createHmac('sha256', secret).update(`${ts}.${corps}`).digest('hex'),
  });
  const corps = JSON.stringify({
    event: 'transaction.success',
    data: { id: 'tx-1', status: 'SUCCESS', type: 'PAIEMENT' },
  });

  it('accepte un webhook correctement signé', () => {
    expect(driver.lireWebhook(Buffer.from(corps), signer(corps))).toEqual({
      referenceFournisseur: 'tx-1',
      etat: 'SUCCES',
    });
  });

  it('refuse une mauvaise signature ou un horodatage trop ancien', () => {
    expect(driver.lireWebhook(Buffer.from(corps), signer(corps, maintenant, 'autre'))).toBeNull();
    expect(driver.lireWebhook(Buffer.from(corps), signer(corps, maintenant - 301))).toBeNull();
    expect(driver.lireWebhook(Buffer.from(`${corps} `), signer(corps))).toBeNull();
  });

  it('traduit un échec et ignore les autres événements', () => {
    const echec = JSON.stringify({ event: 'transaction.failed', data: { id: 'tx-2' } });
    expect(driver.lireWebhook(Buffer.from(echec), signer(echec))?.etat).toBe('ECHOUE');
    const autre = JSON.stringify({ event: 'webhook.test', data: {} });
    expect(driver.lireWebhook(Buffer.from(autre), signer(autre))).toBeNull();
  });

  it('initie un softpay Orange et renvoie la page de paiement', async () => {
    const appels: Array<{ url: string; init: RequestInit }> = [];
    const original = globalThis.fetch;
    globalThis.fetch = (async (url: string, init: RequestInit) => {
      appels.push({ url, init });
      return new Response(
        JSON.stringify({
          success: true,
          data: { id: 'tx-9', status: 'PENDING', checkout_url: 'https://pay/x', instructions: '' },
          code: 201,
        }),
        { status: 201 },
      );
    }) as typeof fetch;
    try {
      const r = await driver.initier({
        paiementId: 'paie-1',
        montant: 2500,
        moyen: 'MOBILE_MONEY_ORANGE',
        telephone: '+237690123456',
        description: 'Commande',
        client: { prenom: 'Awa', nom: 'Ngo' },
      });
      expect(r).toEqual({
        referenceFournisseur: 'tx-9',
        etat: 'EN_ATTENTE',
        urlPaiement: 'https://pay/x',
        instructions: null,
      });
      expect(appels[0].url).toBe('https://sandbox-api.saspay.me/api/v1/payments/softpay/');
      const entetes = appels[0].init.headers as Record<string, string>;
      expect(entetes.Authorization).toBe('Bearer sk_test_abc');
      expect(entetes['Idempotency-Key']).toBe('paie-1');
      expect(JSON.parse(String(appels[0].init.body))).toMatchObject({
        amount: '2500.00',
        currency: 'XAF',
        country: 'CM',
        network: 'orange_cm',
        customer: { phone: '+237690123456' },
      });
    } finally {
      globalThis.fetch = original;
    }
  });
});

describe('PaiementsService.appliquer', () => {
  function service(dejaApplique: boolean) {
    const payees: string[] = [];
    const prisma = {
      tentativePaiement: {
        findUnique: async () => ({
          id: 't1',
          statut: 'EN_ATTENTE',
          paiementId: 'p1',
          paiement: { passageCommandeId: 'pc1' },
        }),
        updateMany: async () => ({ count: dejaApplique ? 0 : 1 }),
      },
      paiement: { updateMany: async () => ({ count: dejaApplique ? 0 : 1 }) },
      $transaction: async (ops: Promise<unknown>[]) => Promise.all(ops),
    } as unknown as PrismaService;
    const commandes = {
      marquerPayee: async (passage: string) => {
        payees.push(passage);
        return true;
      },
    } as unknown as CommandeService;
    const driver = new SimulateurDriver();
    const versements = {} as VersementsService;
    return { s: new PaiementsService(prisma, commandes, driver, versements), payees };
  }

  it('un succès paie la commande', async () => {
    const { s, payees } = service(false);
    await s.appliquer('ref', 'SUCCES');
    expect(payees).toEqual(['pc1']);
  });

  it('un succès rejoué (webhook en double) ne paie pas deux fois', async () => {
    const { s, payees } = service(true);
    await s.appliquer('ref', 'SUCCES');
    expect(payees).toEqual([]);
  });

  it('un échec ne paie pas', async () => {
    const { s, payees } = service(false);
    await s.appliquer('ref', 'ECHOUE');
    expect(payees).toEqual([]);
  });
});
