/**
 * Fonctions de test (code OTP fixe, comptes de test sans OTP, contenu de
 * démo, paiement simulé) : utiles en dev et pendant la recette, dangereuses
 * à l'ouverture publique. En production, l'API refuse de démarrer si l'une
 * d'elles est active, sauf dérogation explicite
 * (AUTORISER_MODE_TEST_PRODUCTION=true, réservée à la recette).
 */
export function fonctionsDeTestActives(env: Record<string, unknown>): string[] {
  const defini = (cle: string) => typeof env[cle] === 'string' && (env[cle] as string).trim() !== '';
  const actives: string[] = [];
  if (defini('OTP_TEST_CODE')) actives.push('OTP_TEST_CODE (code OTP fixe)');
  for (const prefixe of ['SEED_CLIENT', 'SEED_VENDEUR', 'SEED_LIVREUR', 'SEED_DEV']) {
    if (defini(`${prefixe}_TELEPHONE`) && defini(`${prefixe}_MOT_DE_PASSE`)) {
      actives.push(`${prefixe}_* (compte de test sans OTP)`);
    }
  }
  if (env.SEED_DEMO === true || env.SEED_DEMO === 'true') actives.push('SEED_DEMO (contenu de démo)');
  if ((env.PAIEMENT_DRIVER ?? 'simulateur') === 'simulateur') {
    actives.push('PAIEMENT_DRIVER=simulateur (faux paiements)');
  }
  return actives;
}

/** Message d'erreur si la production démarre en mode test, sinon `null`. */
export function refusModeTestProduction(env: Record<string, unknown>): string | null {
  if (env.NODE_ENV !== 'production') return null;
  const actives = fonctionsDeTestActives(env);
  if (actives.length === 0) return null;
  // Le paiement simulé n'est jamais accepté en production (PaiementsModule).
  const derogation = env.AUTORISER_MODE_TEST_PRODUCTION === true || env.AUTORISER_MODE_TEST_PRODUCTION === 'true';
  const bloquantes = derogation ? actives.filter((a) => a.startsWith('PAIEMENT_DRIVER')) : actives;
  if (bloquantes.length === 0) return null;
  return (
    `Fonctions de test actives en production : ${bloquantes.join(', ')}. ` +
    'Retire ces variables avant l’ouverture' +
    (derogation ? '.' : ' (ou AUTORISER_MODE_TEST_PRODUCTION=true pendant la recette seulement).')
  );
}
