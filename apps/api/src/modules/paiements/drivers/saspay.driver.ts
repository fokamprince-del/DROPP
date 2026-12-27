import { createHmac, timingSafeEqual } from 'node:crypto';

import { Logger, ServiceUnavailableException, BadRequestException } from '@nestjs/common';

import type {
  DemandePaiement,
  DriverPaiement,
  EtatFournisseur,
  NotificationFournisseur,
  PaiementInitie,
} from './driver-paiement.contract.js';

export type ConfigSaspay = {
  /** https://api.saspay.me/api/v1 (live) ou https://sandbox-api.saspay.me/api/v1. */
  urlApi: string;
  /** sk_live_… ou sk_test_… (portée PAYIN ou BOTH). */
  cleApi: string;
  /** signing_secret du webhook (affiché une seule fois dans le tableau de bord). */
  secretWebhook: string;
  /** Codes réseau SasPay du Cameroun (liste : GET /networks/). */
  reseauMtn: string;
  reseauOrange: string;
};

/** Écart toléré entre l'horodatage du webhook et notre horloge (doc SasPay). */
const TOLERANCE_HORLOGE_S = 300;
const DELAI_APPEL_MS = 15_000;

type ReponseSaspay<T> = { success: boolean; data?: T; error?: unknown; code?: number };

/**
 * SasPay : MTN MoMo et Orange Money (https://docs.saspay.me).
 *
 * - initier : `POST /payments/softpay/` ; MTN pousse un USSD, Orange peut
 *   renvoyer une `checkout_url` à ouvrir par le client ;
 * - verifier : `GET /payments/{id}/verify/` ;
 * - webhook : HMAC-SHA256 hex de `"{timestamp}.{corps brut}"` dans
 *   `X-Webhook-Signature`, horodatage dans `X-Webhook-Timestamp`.
 *
 * À confirmer avec SasPay avant la production : codes réseau CM et champs
 * obligatoires du softpay au Cameroun (la doc ne montre que le Bénin).
 */
export class SaspayDriver implements DriverPaiement {
  readonly fournisseur = 'SASPAY' as const;
  private readonly logger = new Logger(SaspayDriver.name);

  constructor(
    private readonly config: ConfigSaspay,
    private readonly maintenantS: () => number = () => Math.floor(Date.now() / 1000),
  ) {}

  async initier(demande: DemandePaiement): Promise<PaiementInitie> {
    const data = await this.appeler<{
      id: string;
      status: string;
      checkout_url?: string;
      instructions?: string;
    }>('POST', '/payments/softpay/', {
      idempotence: demande.paiementId,
      corps: {
        amount: demande.montant.toFixed(2),
        currency: 'XAF',
        country: 'CM',
        network:
          demande.moyen === 'MOBILE_MONEY_ORANGE' ? this.config.reseauOrange : this.config.reseauMtn,
        description: demande.description,
        customer: {
          first_name: demande.client.prenom,
          last_name: demande.client.nom,
          phone: demande.telephone,
          ...(demande.client.email ? { email: demande.client.email } : {}),
        },
      },
    });
    return {
      referenceFournisseur: data.id,
      etat: etatDepuis(data.status),
      urlPaiement: data.checkout_url || null,
      instructions: data.instructions || null,
    };
  }

  async verifier(referenceFournisseur: string): Promise<EtatFournisseur> {
    const data = await this.appeler<{ status: string }>(
      'GET',
      `/payments/${encodeURIComponent(referenceFournisseur)}/verify/`,
    );
    return etatDepuis(data.status);
  }

  lireWebhook(
    corpsBrut: Buffer,
    entetes: Record<string, string | string[] | undefined>,
  ): NotificationFournisseur | null {
    const signature = entete(entetes, 'x-webhook-signature');
    const horodatage = entete(entetes, 'x-webhook-timestamp');
    if (!signature || !horodatage || !/^\d+$/.test(horodatage)) return null;
    if (Math.abs(this.maintenantS() - Number(horodatage)) > TOLERANCE_HORLOGE_S) {
      this.logger.warn('Webhook SasPay refusé : horodatage hors tolérance.');
      return null;
    }
    const attendue = createHmac('sha256', this.config.secretWebhook)
      .update(`${horodatage}.`)
      .update(corpsBrut)
      .digest('hex');
    const a = Buffer.from(attendue, 'utf8');
    const b = Buffer.from(signature.toLowerCase(), 'utf8');
    if (a.length !== b.length || !timingSafeEqual(a, b)) {
      this.logger.warn('Webhook SasPay refusé : signature invalide.');
      return null;
    }

    let charge: { event?: string; data?: { id?: string; status?: string; type?: string } };
    try {
      charge = JSON.parse(corpsBrut.toString('utf8'));
    } catch {
      return null;
    }
    const evenement = charge.event ?? '';
    const id = charge.data?.id;
    // Seuls les paiements entrants nous intéressent ici.
    if (!id || !evenement.startsWith('transaction.')) return null;
    const etat: EtatFournisseur | null =
      evenement === 'transaction.success'
        ? 'SUCCES'
        : evenement === 'transaction.failed' || evenement === 'transaction.cancelled'
          ? 'ECHOUE'
          : null;
    return etat ? { referenceFournisseur: id, etat } : null;
  }

  private async appeler<T>(
    methode: 'GET' | 'POST',
    chemin: string,
    options: { corps?: unknown; idempotence?: string } = {},
  ): Promise<T> {
    let reponse: Response;
    try {
      reponse = await fetch(`${this.config.urlApi.replace(/\/$/, '')}${chemin}`, {
        method: methode,
        headers: {
          Authorization: `Bearer ${this.config.cleApi}`,
          Accept: 'application/json',
          ...(options.corps ? { 'Content-Type': 'application/json' } : {}),
          ...(options.idempotence ? { 'Idempotency-Key': options.idempotence } : {}),
        },
        ...(options.corps ? { body: JSON.stringify(options.corps) } : {}),
        signal: AbortSignal.timeout(DELAI_APPEL_MS),
      });
    } catch (erreur) {
      this.logger.error(`SasPay injoignable (${methode} ${chemin}) : ${String(erreur)}`);
      throw new ServiceUnavailableException('Le service de paiement est indisponible. Réessaie.');
    }

    const json = (await reponse.json().catch(() => null)) as ReponseSaspay<T> | null;
    if (reponse.ok && json?.success && json.data) return json.data;

    this.logger.error(
      `SasPay ${methode} ${chemin} → ${reponse.status} ${JSON.stringify(json?.error ?? null)}`,
    );
    if (reponse.status >= 500 || reponse.status === 429 || reponse.status === 401 || reponse.status === 403) {
      throw new ServiceUnavailableException('Le service de paiement est indisponible. Réessaie.');
    }
    throw new BadRequestException(
      'Le paiement a été refusé. Vérifie le numéro et le moyen de paiement.',
    );
  }
}

function etatDepuis(statut: string | undefined): EtatFournisseur {
  switch ((statut ?? '').toUpperCase()) {
    case 'SUCCESS':
      return 'SUCCES';
    case 'FAILED':
    case 'CANCELLED':
      return 'ECHOUE';
    default:
      return 'EN_ATTENTE';
  }
}

function entete(
  entetes: Record<string, string | string[] | undefined>,
  nom: string,
): string | undefined {
  const v = entetes[nom];
  return Array.isArray(v) ? v[0] : v;
}
