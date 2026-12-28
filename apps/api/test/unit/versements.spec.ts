import type { Prisma } from '@dropp/database';

import {
  enregistrerOperation,
  operationAnnulationVente,
  operationLiberation,
  operationPaiement,
  operationRemise,
  operationVersement,
  type OperationComptable,
} from '../../src/modules/comptabilite/ecritures.js';
import { SaspayDriver } from '../../src/modules/paiements/drivers/saspay.driver.js';
import { moyenProbable } from '../../src/modules/paiements/versements/versements.service.js';

describe('écritures comptables', () => {
  const solde = (operations: OperationComptable[]) => {
    const comptes: Record<string, number> = {};
    for (const o of operations) {
      for (const l of o.lignes) {
        comptes[l.compte] = (comptes[l.compte] ?? 0) + (l.debit ?? 0) - (l.credit ?? 0);
      }
    }
    return comptes;
  };

  it('deux boutiques, une refusée : tout est soldé, il reste la part DROPP', () => {
    const a = { net: 9_200, commission: 800, frais: 1_500 };
    const b = { net: 4_600, commission: 400, frais: 1_000 };
    const comptes = solde([
      operationPaiement('c', 'p', [a, b]),
      operationAnnulationVente('b', b),
      operationVersement('v1', 'REMBOURSEMENT', 6_000),
      operationRemise('m', 1_500, 1_125),
      operationVersement('v2', 'LIVREUR', 1_125),
      operationLiberation('a', a.net, a.commission),
      operationVersement('v3', 'VENDEUR', 9_200),
    ]);
    expect(comptes).toEqual({
      TRESORERIE_AGREGATEUR: 1_175,
      SEQUESTRE_VENDEURS: 0,
      COMMISSIONS_EN_ATTENTE: 0,
      LIVRAISON_EN_ATTENTE: 0,
      DETTES_VENDEURS: 0,
      DETTES_LIVREURS: 0,
      REMBOURSEMENTS_CLIENTS: 0,
      PRODUIT_COMMISSIONS: -800,
      PRODUIT_LIVRAISON: -375,
    });
  });

  it('refuse une écriture déséquilibrée', async () => {
    const tx = {} as Prisma.TransactionClient;
    await expect(
      enregistrerOperation(tx, {
        type: 'X',
        description: '',
        lignes: [{ compte: 'TRESORERIE_AGREGATEUR', debit: 10 }],
      }),
    ).rejects.toThrow('déséquilibrée');
  });
});

describe('moyenProbable', () => {
  it.each([
    ['+237677123456', 'MOBILE_MONEY_MTN'],
    ['+237651123456', 'MOBILE_MONEY_MTN'],
    ['+237699123456', 'MOBILE_MONEY_ORANGE'],
    ['+237656123456', 'MOBILE_MONEY_ORANGE'],
    ['+237620123456', null],
  ])('%s → %s', (numero, attendu) => {
    expect(moyenProbable(numero)).toBe(attendu);
  });
});

describe('SaspayDriver.transferer', () => {
  const driver = new SaspayDriver({
    urlApi: 'https://sandbox-api.saspay.me/api/v1',
    cleApi: 'sk_test_abc',
    secretWebhook: 's',
    reseauMtn: 'mtn_cm',
    reseauOrange: 'orange_cm',
  });
  const demande = {
    versementId: 'v-1',
    montant: 9200,
    moyen: 'MOBILE_MONEY_MTN' as const,
    telephone: '+237677889900',
    description: 'DROPP',
    beneficiaire: { prenom: 'Awa', nom: 'Ngo' },
  };
  afterEach(() => vi.unstubAllGlobals());

  const repondre = (statut: number, corps: unknown) => {
    const fetch = vi.fn(async (_url: string, _init: RequestInit) =>
      new Response(JSON.stringify(corps), { status: statut }),
    );
    vi.stubGlobal('fetch', fetch);
    return fetch;
  };

  it('accepte la réponse « à plat » de la doc et envoie la clé d’idempotence', async () => {
    const fetch = repondre(201, { message: 'ok', id: 'po-1' });
    expect(await driver.transferer(demande)).toEqual({ issue: 'ACCEPTE', referenceFournisseur: 'po-1' });
    const [url, init] = fetch.mock.calls[0];
    expect(url).toBe('https://sandbox-api.saspay.me/api/v1/payouts/initialize/');
    expect((init.headers as Record<string, string>)['Idempotency-Key']).toBe('v-1');
    expect(JSON.parse(String(init.body))).toMatchObject({
      amount: '9200.00',
      currency: 'XAF',
      country: 'CM',
      method: 'mtn_cm',
      recipient: { msisdn: '677889900' },
    });
  });

  it('accepte aussi l’enveloppe {success, data}', async () => {
    repondre(201, { success: true, data: { id: 'po-2' } });
    expect(await driver.transferer(demande)).toMatchObject({ issue: 'ACCEPTE', referenceFournisseur: 'po-2' });
  });

  it('un 422 est un refus net', async () => {
    repondre(422, { success: false, error: { code: 'wallet_frozen' } });
    expect((await driver.transferer(demande)).issue).toBe('REFUSE');
  });

  it.each([409, 429, 500, 504])('un %i est incertain : l’argent est peut-être parti', async (statut) => {
    repondre(statut, {});
    expect((await driver.transferer(demande)).issue).toBe('INCERTAIN');
  });

  it('une coupure réseau est incertaine', async () => {
    vi.stubGlobal('fetch', async () => {
      throw new TypeError('fetch failed');
    });
    expect((await driver.transferer(demande)).issue).toBe('INCERTAIN');
  });
});
