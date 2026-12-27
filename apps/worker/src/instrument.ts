import * as Sentry from '@sentry/node';

/**
 * Suivi des erreurs (Sentry), chargé avant tout le reste dans main.ts.
 * Sans SENTRY_DSN, rien n'est envoyé. Aucune donnée personnelle : ni IP,
 * ni en-têtes d'authentification, ni corps de requête (mots de passe,
 * numéros Mobile Money).
 */
const dsn = process.env.SENTRY_DSN?.trim();
if (dsn) {
  Sentry.init({
    dsn,
    environment: process.env.SENTRY_ENVIRONNEMENT?.trim() || process.env.NODE_ENV || 'development',
    release: process.env.SENTRY_RELEASE?.trim() || undefined,
    serverName: 'worker',
    // Rien de personnel : ni utilisateur, ni cookies, ni en-têtes, ni corps.
    dataCollection: {
      userInfo: false,
      cookies: false,
      httpHeaders: false,
      httpBodies: [],
      urlQueryParams: false,
    },
    tracesSampleRate: 0,
    beforeSend(event) {
      if (event.request) {
        delete event.request.data;
        delete event.request.cookies;
        if (event.request.headers) {
          delete event.request.headers.authorization;
          delete event.request.headers.cookie;
          delete event.request.headers['x-webhook-signature'];
        }
      }
      delete event.user;
      return event;
    },
  });
}

/** Signale une erreur inattendue (sans effet si Sentry est désactivé). */
export function signalerErreur(erreur: unknown, contexte?: Record<string, unknown>): void {
  if (!dsn) return;
  Sentry.captureException(erreur, contexte ? { extra: contexte } : undefined);
}
