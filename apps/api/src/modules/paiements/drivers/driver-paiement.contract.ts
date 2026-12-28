import type { FournisseurPaiement, MoyenPaiement } from '@dropp/database';

export const DRIVER_PAIEMENT = Symbol('DRIVER_PAIEMENT');

/** État d'un paiement chez le fournisseur, ramené à nos trois cas. */
export type EtatFournisseur = 'EN_ATTENTE' | 'SUCCES' | 'ECHOUE';

export type DemandePaiement = {
  /** Notre id de paiement : sert de clé d'idempotence chez le fournisseur. */
  paiementId: string;
  /** XAF entiers. */
  montant: number;
  moyen: MoyenPaiement;
  /** E.164 : +2376XXXXXXXX. */
  telephone: string;
  description: string;
  client: { prenom: string; nom: string; email?: string | null };
};

export type PaiementInitie = {
  referenceFournisseur: string;
  etat: EtatFournisseur;
  /** Page à ouvrir par le client (Orange Money chez certains agrégateurs). */
  urlPaiement?: string | null;
  /** Consigne à afficher (code USSD…), si le fournisseur en donne une. */
  instructions?: string | null;
};

export type NotificationFournisseur = {
  referenceFournisseur: string;
  etat: EtatFournisseur;
};

export type DemandeTransfert = {
  /** Notre id de versement : clé d'idempotence, réutilisée à chaque relance. */
  versementId: string;
  /** XAF entiers. */
  montant: number;
  moyen: MoyenPaiement;
  /** Numéro crédité, E.164 : +2376XXXXXXXX. */
  telephone: string;
  description: string;
  beneficiaire: { prenom: string; nom: string };
};

/**
 * ACCEPTE : le fournisseur a pris l'ordre. REFUSE : rien n'est parti, on peut
 * recommencer avec un nouveau versement. INCERTAIN : l'argent est peut-être
 * parti ; ne jamais créer un second versement sans vérifier.
 */
export type ResultatTransfert =
  | { issue: 'ACCEPTE'; referenceFournisseur: string }
  | { issue: 'REFUSE'; motif: string }
  | { issue: 'INCERTAIN'; motif: string };

/**
 * Encaissement et versement Mobile Money (MTN, Orange). Un driver ne touche jamais à la
 * base : le service de paiement fait foi.
 */
export interface DriverPaiement {
  readonly fournisseur: FournisseurPaiement;

  /** Pousse la demande au téléphone du client (USSD) ou renvoie une page. */
  initier(demande: DemandePaiement): Promise<PaiementInitie>;

  /** État réel chez le fournisseur (vérification de secours). */
  verifier(referenceFournisseur: string): Promise<EtatFournisseur>;

  /** Envoie de l'argent vers un compte Mobile Money. Ne lève pas d'erreur. */
  transferer(demande: DemandeTransfert): Promise<ResultatTransfert>;

  /** État réel d'un transfert accepté. */
  verifierTransfert(referenceFournisseur: string): Promise<EtatFournisseur>;

  /**
   * Webhook : vérifie la signature sur le corps **brut** et renvoie la
   * notification, ou `null` si elle est invalide ou sans intérêt.
   */
  lireWebhook(
    corpsBrut: Buffer,
    entetes: Record<string, string | string[] | undefined>,
  ): NotificationFournisseur | null;
}
