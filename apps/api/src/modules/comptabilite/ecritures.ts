import type { Prisma } from '@dropp/database';

/** Codes du plan comptable (créés par la migration `versements_comptabilite`). */
export type CodeCompte =
  | 'TRESORERIE_AGREGATEUR'
  | 'SEQUESTRE_VENDEURS'
  | 'COMMISSIONS_EN_ATTENTE'
  | 'LIVRAISON_EN_ATTENTE'
  | 'DETTES_VENDEURS'
  | 'DETTES_LIVREURS'
  | 'REMBOURSEMENTS_CLIENTS'
  | 'PRODUIT_COMMISSIONS'
  | 'PRODUIT_LIVRAISON';

export type LigneEcriture = { compte: CodeCompte; debit?: number; credit?: number };

export type OperationComptable = {
  type: string;
  description: string;
  lignes: LigneEcriture[];
  paiementId?: string;
};

type PartVente = { net: number; commission: number; frais: number };

const somme = (parts: PartVente[], cle: keyof PartVente) =>
  parts.reduce((t, p) => t + p[cle], 0);

/** Le client a payé : tout est dû à quelqu'un tant que rien n'est livré. */
export function operationPaiement(commandeId: string, paiementId: string, parts: PartVente[]): OperationComptable {
  const net = somme(parts, 'net');
  const commission = somme(parts, 'commission');
  const frais = somme(parts, 'frais');
  return {
    type: 'PAIEMENT_COMMANDE',
    description: `Commande ${commandeId}`,
    paiementId,
    lignes: [
      { compte: 'TRESORERIE_AGREGATEUR', debit: net + commission + frais },
      { compte: 'SEQUESTRE_VENDEURS', credit: net },
      { compte: 'COMMISSIONS_EN_ATTENTE', credit: commission },
      { compte: 'LIVRAISON_EN_ATTENTE', credit: frais },
    ],
  };
}

/** Vente refusée : articles, commission et frais sont dus au client. */
export function operationAnnulationVente(sousCommandeId: string, p: PartVente): OperationComptable {
  return {
    type: 'ANNULATION_VENTE',
    description: `Vente ${sousCommandeId}`,
    lignes: [
      { compte: 'SEQUESTRE_VENDEURS', debit: p.net },
      { compte: 'COMMISSIONS_EN_ATTENTE', debit: p.commission },
      { compte: 'LIVRAISON_EN_ATTENTE', debit: p.frais },
      { compte: 'REMBOURSEMENTS_CLIENTS', credit: p.net + p.commission + p.frais },
    ],
  };
}

/** Commande remise : les frais se partagent entre le livreur et DROPP. */
export function operationRemise(missionId: string, frais: number, partLivreur: number): OperationComptable {
  return {
    type: 'REMISE_COMMANDE',
    description: `Mission ${missionId}`,
    lignes: [
      { compte: 'LIVRAISON_EN_ATTENTE', debit: frais },
      { compte: 'DETTES_LIVREURS', credit: partLivreur },
      { compte: 'PRODUIT_LIVRAISON', credit: frais - partLivreur },
    ],
  };
}

/** Séquestre libéré : le net est dû au vendeur, la commission est acquise. */
export function operationLiberation(sousCommandeId: string, net: number, commission: number): OperationComptable {
  return {
    type: 'LIBERATION_SEQUESTRE',
    description: `Vente ${sousCommandeId}`,
    lignes: [
      { compte: 'SEQUESTRE_VENDEURS', debit: net },
      { compte: 'COMMISSIONS_EN_ATTENTE', debit: commission },
      { compte: 'DETTES_VENDEURS', credit: net },
      { compte: 'PRODUIT_COMMISSIONS', credit: commission },
    ],
  };
}

const COMPTE_DETTE = {
  VENDEUR: 'DETTES_VENDEURS',
  LIVREUR: 'DETTES_LIVREURS',
  REMBOURSEMENT: 'REMBOURSEMENTS_CLIENTS',
} as const satisfies Record<string, CodeCompte>;

/** Versement exécuté (hors frais de l'agrégateur, à relever chez lui). */
export function operationVersement(
  versementId: string,
  type: keyof typeof COMPTE_DETTE,
  montant: number,
): OperationComptable {
  return {
    type: `VERSEMENT_${type}`,
    description: `Versement ${versementId}`,
    lignes: [
      { compte: COMPTE_DETTE[type], debit: montant },
      { compte: 'TRESORERIE_AGREGATEUR', credit: montant },
    ],
  };
}

/**
 * Enregistre un journal équilibré. À appeler dans la transaction qui change
 * l'état, après sa garde atomique : l'écriture hérite ainsi de son
 * idempotence.
 */
export async function enregistrerOperation(
  tx: Prisma.TransactionClient,
  operation: OperationComptable,
): Promise<void> {
  const lignes = operation.lignes.filter((l) => (l.debit ?? 0) !== 0 || (l.credit ?? 0) !== 0);
  const ecart = lignes.reduce((t, l) => t + (l.debit ?? 0) - (l.credit ?? 0), 0);
  if (Math.abs(ecart) > 0.001) {
    throw new Error(`Écriture ${operation.type} déséquilibrée de ${ecart}.`);
  }
  if (lignes.length === 0) return;
  await tx.journalComptable.create({
    data: {
      typeOperation: operation.type,
      description: operation.description,
      statut: 'VALIDE',
      ecritures: {
        create: lignes.map((l) => ({
          compte: { connect: { code: l.compte } },
          debit: l.debit ?? 0,
          credit: l.credit ?? 0,
          ...(operation.paiementId && { paiement: { connect: { id: operation.paiementId } } }),
        })),
      },
    },
  });
}
