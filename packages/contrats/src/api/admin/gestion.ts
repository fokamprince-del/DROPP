/**
 * Réponses des routes admin de gestion (API → admin web).
 * Sources : apps/api/src/modules/{admin,kyc,commandes,paiements/versements}.
 */
import type { Pagination, StatutMission } from './livraison.js'

export interface PageAdmin<T> {
  donnees: T[]
  pagination: Pagination
}

export interface PersonneAdmin {
  prenom: string
  nom: string
  telephone: string | null
}

export interface StatsAdmin {
  utilisateurs: { total: number; nouveauxCeMois: number; actifs: number }
  vendeurs: { total: number; actifs: number; enAttenteKyc: number }
  produits: { total: number; publies: number }
  commandes: { total: number; ceMois: number }
  moderation: { signalementsOuverts: number; dossiersKycEnAttente: number }
}

// ── KYC ─────────────────────────────────────────────────────────────────

export type StatutDossierKyc =
  | 'EN_ATTENTE'
  | 'EN_COURS_VERIFICATION'
  | 'EN_ATTENTE_REVUE_ADMIN'
  | 'VALIDE'
  | 'REJETE'

export interface DossierKycResume {
  id: string
  statut: StatutDossierKyc
  scoreFaceMatch: number | string | null
  dateSoumission: string | null
  vendeur: { utilisateur: PersonneAdmin; boutique: { nom: string } | null }
}

export interface DossierKycDetail {
  id: string
  statut: StatutDossierKyc
  nomLegal: string | null
  prenomLegal: string | null
  numeroCni: string | null
  dateNaissance: string | null
  lieuNaissance: string | null
  dateEtablissement: string | null
  dateExpiration: string | null
  scoreFaceMatch: number | string | null
  motifRejet: string | null
  vendeur: { utilisateur: PersonneAdmin & { email: string | null } }
  documents: { id: string; typeDocument: string; statut: string; urlConsultation: string }[]
  revues: {
    statut: string
    commentaire: string | null
    dateRevue: string
    administrateur: { prenom: string; nom: string }
  }[]
}

// ── Modération et utilisateurs ──────────────────────────────────────────

export type StatutSignalementAdmin = 'OUVERT' | 'EN_COURS' | 'TRAITE' | 'REJETE'
export type ActionModerationAdmin = 'AUCUNE' | 'MASQUER' | 'SUPPRIMER' | 'SUSPENDRE' | 'REJETER'

export interface SignalementAdmin {
  id: string
  motif: string
  description: string | null
  statut: StatutSignalementAdmin
  priorite: string
  dateCreation: string
  utilisateur: { id: string; prenom: string; nom: string }
  publication: { id: string } | null
  commentaire: { id: string } | null
  produit: { id: string; nom: string } | null
  boutique: { id: string; nom: string } | null
  messageId: string | null
}

export type StatutCompteAdmin =
  | 'EN_ATTENTE_VERIFICATION'
  | 'ACTIF'
  | 'SUSPENDU_TEMP'
  | 'SUSPENDU_DEF'
  | 'SUPPRIME'

export interface UtilisateurAdmin extends PersonneAdmin {
  id: string
  email: string | null
  statutCompte: StatutCompteAdmin
  dateInscription: string
  telephoneVerifieLe: string | null
  vendeur: { statutVendeur: string } | null
  roles: string[]
}

// ── Commandes ───────────────────────────────────────────────────────────

export type StatutCommandeAdmin =
  | 'EN_ATTENTE_PAIEMENT'
  | 'NOUVELLE'
  | 'EN_COURS'
  | 'EXPEDIEE'
  | 'LIVREE'
  | 'ANNULEE'
  | 'EN_LITIGE'

export interface CommandeAdminResume {
  id: string
  statut: StatutCommandeAdmin
  montantTotal: number
  dateCreation: string
  client: PersonneAdmin
  statutMission: StatutMission | null
  boutiques: string[]
}

export interface CommandeAdminDetail {
  id: string
  statut: StatutCommandeAdmin
  montantTotal: number
  fraisLivraison: number
  creneauLivraison: string | null
  dateCreation: string
  client: PersonneAdmin
  adresse: { ville: string; quartier: string | null; lieu: string; indications: string | null } | null
  paiements: {
    id: string
    statut: string
    montant: number
    moyenPaiement: MoyenPaiementAdmin
    telephone: string | null
    referenceExterne: string | null
    dateCreation: string
  }[]
  mission: { statut: StatutMission; livreur: PersonneAdmin | null } | null
  ventes: {
    id: string
    statut: StatutCommandeAdmin
    boutique: string
    sousTotal: number
    fraisLivraison: number
    commission: number
    net: number
    motifRefus: string | null
    sequestre: {
      statut: 'BLOQUE' | 'LIBERE' | 'REMBOURSE'
      dateLiberation: string | null
      dateLiberationPrevue: string | null
    } | null
    litiges: { id: string; motif: string; statut: string; dateCreation: string }[]
    articles: {
      id: string
      nom: string
      quantite: number
      prixUnitaire: number
      etiquette?: {
        code: string
        statut: string
        scans: { etape: string; date: string; livreur: string }[]
      }
    }[]
  }[]
}

// ── Versements ──────────────────────────────────────────────────────────

export type MoyenPaiementAdmin = 'MOBILE_MONEY_MTN' | 'MOBILE_MONEY_ORANGE'
export type TypeVersementAdmin = 'VENDEUR' | 'LIVREUR' | 'REMBOURSEMENT'
export type StatutVersementAdmin = 'EN_ATTENTE' | 'ENVOYE' | 'EFFECTUE' | 'ECHOUE'

/** Ligne à payer : vente libérée, mission remise ou remboursement. */
export interface VersementAFaire {
  type: TypeVersementAdmin
  sourceId: string
  commandeId: string
  beneficiaire: { id: string; prenom: string; nom: string; boutique: string | null }
  montant: number
  /** null : pas de numéro Mobile Money, paiement manuel seulement. */
  telephone: string | null
  /** null : opérateur à choisir. */
  moyen: MoyenPaiementAdmin | null
  date: string | null
}

export interface VersementsAFaire {
  vendeurs: VersementAFaire[]
  livreurs: VersementAFaire[]
  remboursements: VersementAFaire[]
  /** Ventes bloquées par un litige ouvert. */
  geles: (VersementAFaire & { motif: string | null })[]
}

export interface VersementAdmin {
  id: string
  type: TypeVersementAdmin
  statut: StatutVersementAdmin
  montant: number
  moyenPaiement: MoyenPaiementAdmin
  telephone: string
  manuel: boolean
  referenceFournisseur: string | null
  note: string | null
  dateCreation: string
  dateExecution: string | null
  beneficiaire: { id: string; prenom: string; nom: string }
  administrateur: { prenom: string; nom: string }
  /** EN_ATTENTE depuis moins d'une heure : peut être relancé sans risque. */
  relancable: boolean
}

export interface ResultatVersement {
  id: string
  statut: StatutVersementAdmin
  montant: number
  note: string | null
}

// ── Paramètres ──────────────────────────────────────────────────────────

export interface ParametreAdmin {
  cle: string
  description: string
  type: 'taux' | 'entier'
  valeur: number
  valeurParDefaut: number
  min: number
  max: number
  personnalise: boolean
}
