import { validationSchema } from '../../src/configuration/validation.js';
import {
  fonctionsDeTestActives,
  refusModeTestProduction,
} from '../../src/configuration/mode-test.js';

const prod = {
  NODE_ENV: 'production',
  PAIEMENT_DRIVER: 'saspay',
};

describe('mode test en production', () => {
  it('hors production, rien n’est refusé', () => {
    expect(refusModeTestProduction({ NODE_ENV: 'development', OTP_TEST_CODE: '123456' })).toBeNull();
  });

  it('production propre : démarrage accepté', () => {
    expect(refusModeTestProduction(prod)).toBeNull();
  });

  it('code OTP fixe, compte de test ou démo : refusés', () => {
    const env = {
      ...prod,
      OTP_TEST_CODE: '123456',
      SEED_DEV_TELEPHONE: '+237600000003',
      SEED_DEV_MOT_DE_PASSE: 'x',
      SEED_DEMO: 'true',
    };
    expect(fonctionsDeTestActives(env)).toHaveLength(3);
    expect(refusModeTestProduction(env)).toContain('OTP_TEST_CODE');
  });

  it('un compte de test incomplet (sans mot de passe) n’est pas actif', () => {
    expect(refusModeTestProduction({ ...prod, SEED_CLIENT_TELEPHONE: '+237600000001' })).toBeNull();
  });

  it('la dérogation de recette laisse passer, sauf le paiement simulé', () => {
    const recette = { ...prod, OTP_TEST_CODE: '123456', AUTORISER_MODE_TEST_PRODUCTION: true };
    expect(refusModeTestProduction(recette)).toBeNull();
    expect(
      refusModeTestProduction({ ...recette, PAIEMENT_DRIVER: 'simulateur' }),
    ).toContain('PAIEMENT_DRIVER');
  });

  it('le schéma Joi bloque le démarrage avec un message clair', () => {
    const secret = 'x'.repeat(64);
    const complet = {
      NODE_ENV: 'production',
      DATABASE_URL: 'postgresql://u:p@localhost:5432/dropp',
      JWT_ACCESS_SECRET: secret,
      AUTH_PASSWORD_PEPPER: secret,
      AUTH_OTP_PEPPER: secret,
      AUTH_VERIFICATION_SECRET: secret,
      PAIEMENT_DRIVER: 'saspay',
      SASPAY_CLE_API: 'sk_live_abcdefghijklmnop',
      SASPAY_SECRET_WEBHOOK: secret,
    };
    const options = { allowUnknown: true, abortEarly: false };
    expect(validationSchema.validate(complet, options).error).toBeUndefined();
    const { error } = validationSchema.validate(
      { ...complet, OTP_TEST_CODE: '123456', OTP_TEST_DESTINATIONS: '+237600000001' },
      options,
    );
    expect(error?.message).toContain('OTP_TEST_CODE');
  });
});
