import type {
  DemandePaiement,
  DriverPaiement,
  EtatFournisseur,
  NotificationFournisseur,
  PaiementInitie,
} from './driver-paiement.contract.js';

/** Délai avant que le paiement simulé aboutisse (le client « valide »). */
export const DELAI_SIMULATION_MS = 5_000;

/** Un numéro qui finit par ces chiffres simule un refus (solde insuffisant…). */
export const SUFFIXE_ECHEC = '000';

/**
 * Paiement simulé, pour le développement et les tests automatiques. Sans
 * état : l'issue et l'heure de départ sont codées dans la référence, ce qui
 * marche aussi avec plusieurs instances de l'API.
 */
export class SimulateurDriver implements DriverPaiement {
  readonly fournisseur = 'SIMULATEUR' as const;

  constructor(private readonly maintenant: () => number = Date.now) {}

  async initier(demande: DemandePaiement): Promise<PaiementInitie> {
    const issue = demande.telephone.endsWith(SUFFIXE_ECHEC) ? 'e' : 'r';
    return {
      referenceFournisseur: `sim_${this.maintenant()}_${issue}_${demande.paiementId}`,
      etat: 'EN_ATTENTE',
      instructions: 'Paiement simulé : validé automatiquement après quelques secondes.',
    };
  }

  async verifier(referenceFournisseur: string): Promise<EtatFournisseur> {
    const [, debut, issue] = referenceFournisseur.split('_');
    if (this.maintenant() - Number(debut) < DELAI_SIMULATION_MS) return 'EN_ATTENTE';
    return issue === 'e' ? 'ECHOUE' : 'SUCCES';
  }

  lireWebhook(): NotificationFournisseur | null {
    return null;
  }
}
