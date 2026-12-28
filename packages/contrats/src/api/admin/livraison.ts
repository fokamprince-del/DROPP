/**
 * Réponses des routes admin de livraison (API → admin web).
 * Source : apps/api/src/modules/livraison/missions/admin-livraison.service.ts
 */

export const STATUTS_MISSION = [
  'A_ATTRIBUER',
  'ATTRIBUEE',
  'EN_COLLECTE',
  'AU_HUB',
  'EN_REMISE',
  'LIVREE',
  'ANNULEE',
] as const;
export type StatutMission = (typeof STATUTS_MISSION)[number];

export type StatutLivreur = 'ACTIF' | 'SUSPENDU';

/** Arrêt de collecte : une boutique dont la vente est confirmée. */
export interface ArretCollecte {
  sousCommandeId: string;
  boutique: string;
  ville: string | null;
  quartier: string | null;
  telephone: string | null;
  /** Nombre d'étiquettes (une par article). */
  colis: number;
}

export interface MissionAdmin {
  id: string;
  commandeId: string;
  statut: StatutMission;
  tentativesCode: number;
  montantLivreur: number | null;
  dateCreation: string;
  dateAttribution: string | null;
  dateLivraison: string | null;
  livreur: { id: string; utilisateur: { prenom: string; nom: string } } | null;
  commande: {
    creneauLivraison: string | null;
    montantTotal: number;
    client: { prenom: string; nom: string; telephone: string | null };
    adresseLivraison: {
      ville: string;
      quartier: string | null;
      lieu: string;
      indications: string | null;
    } | null;
  };
  etiquettes: { code: string; statut: string }[];
  arrets: ArretCollecte[];
}

export interface Pagination {
  total: number;
  page: number;
  limite: number;
  pages: number;
}

export interface PageMissionsAdmin {
  donnees: MissionAdmin[];
  pagination: Pagination;
}

export interface LivreurAdmin {
  id: string;
  statut: StatutLivreur;
  /** Choisi par le livreur dans l'app. */
  enService: boolean;
  dateCreation: string;
  prenom: string;
  nom: string;
  telephone: string | null;
  missionsEnCours: number;
}
