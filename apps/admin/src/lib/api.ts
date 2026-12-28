/**
 * Client HTTP de l'admin. L'admin ne parle qu'à l'API DROPP.
 *
 * Jetons :
 * - accès : en mémoire seulement (perdu au rechargement, renouvelé aussitôt) ;
 * - rafraîchissement : sessionStorage, propre à l'onglet et effacé à sa
 *   fermeture. On ne garde rien dans localStorage.
 */

export const API_URL = (process.env.NEXT_PUBLIC_API_URL ?? 'http://localhost:3000/v1').replace(/\/$/, '');

const CLE_REFRESH = 'dropp-admin-refresh';

interface Jetons {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export class ErreurApi extends Error {
  constructor(
    readonly statut: number,
    message: string,
  ) {
    super(message);
  }
}

let jetonAcces: string | null = null;
let renouvellement: Promise<boolean> | null = null;
let surExpiration: (() => void) | null = null;

/** Appelé quand la session ne peut plus être renouvelée (retour à la connexion). */
export function quandSessionExpiree(rappel: () => void) {
  surExpiration = rappel;
}

export function aUneSession(): boolean {
  return typeof window !== 'undefined' && sessionStorage.getItem(CLE_REFRESH) !== null;
}

function enregistrer(jetons: Jetons) {
  jetonAcces = jetons.accessToken;
  sessionStorage.setItem(CLE_REFRESH, jetons.refreshToken);
}

export function oublierSession() {
  jetonAcces = null;
  sessionStorage.removeItem(CLE_REFRESH);
}

async function lireErreur(reponse: Response): Promise<ErreurApi> {
  let message = `Erreur ${reponse.status}.`;
  try {
    const corps = (await reponse.json()) as { message?: string | string[] };
    if (Array.isArray(corps.message)) message = corps.message.join(' ');
    else if (corps.message) message = corps.message;
  } catch {
    // Corps vide ou non JSON : on garde le message générique.
  }
  if (reponse.status === 429) message = 'Trop de tentatives. Réessaie dans une minute.';
  return new ErreurApi(reponse.status, message);
}

/** Un seul renouvellement à la fois : le jeton de rafraîchissement tourne. */
function renouveler(): Promise<boolean> {
  renouvellement ??= (async () => {
    const refreshToken = sessionStorage.getItem(CLE_REFRESH);
    if (!refreshToken) return false;
    try {
      const reponse = await fetch(`${API_URL}/auth/refresh`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refreshToken }),
      });
      if (!reponse.ok) {
        oublierSession();
        return false;
      }
      enregistrer((await reponse.json()) as Jetons);
      return true;
    } catch {
      return false;
    }
  })().finally(() => {
    renouvellement = null;
  });
  return renouvellement;
}

export async function appeler<T>(
  chemin: string,
  options: { methode?: 'GET' | 'POST' | 'PUT'; corps?: unknown } = {},
): Promise<T> {
  if (!jetonAcces && aUneSession()) await renouveler();

  const envoyer = () =>
    fetch(`${API_URL}${chemin}`, {
      method: options.methode ?? 'GET',
      headers: {
        ...(options.corps === undefined ? {} : { 'Content-Type': 'application/json' }),
        ...(jetonAcces ? { Authorization: `Bearer ${jetonAcces}` } : {}),
      },
      body: options.corps === undefined ? undefined : JSON.stringify(options.corps),
    });

  let reponse: Response;
  try {
    reponse = await envoyer();
    if (reponse.status === 401 && (await renouveler())) reponse = await envoyer();
  } catch {
    throw new ErreurApi(0, 'API injoignable. Vérifie la connexion.');
  }

  if (reponse.status === 401) {
    oublierSession();
    surExpiration?.();
    throw new ErreurApi(401, 'Session expirée. Reconnecte-toi.');
  }
  if (!reponse.ok) throw await lireErreur(reponse);
  if (reponse.status === 204) return undefined as T;
  return (await reponse.json()) as T;
}

/** Connexion par téléphone ou email. Les comptes non vérifiés sont refusés. */
export async function connecter(identifiant: string, motDePasse: string): Promise<void> {
  let reponse: Response;
  try {
    reponse = await fetch(`${API_URL}/auth/connexion`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ identifiant, motDePasse }),
    });
  } catch {
    throw new ErreurApi(0, 'API injoignable. Vérifie la connexion.');
  }
  if (!reponse.ok) throw await lireErreur(reponse);
  const corps = (await reponse.json()) as Partial<Jetons> & { verificationRequise: boolean };
  if (corps.verificationRequise || !corps.accessToken || !corps.refreshToken) {
    throw new ErreurApi(403, 'Compte non vérifié : termine d’abord l’inscription dans l’application.');
  }
  enregistrer(corps as Jetons);
}

export async function deconnecter(): Promise<void> {
  try {
    if (jetonAcces) await appeler('/auth/deconnexion', { methode: 'POST' });
  } catch {
    // La session locale est effacée quoi qu'il arrive.
  } finally {
    oublierSession();
  }
}
