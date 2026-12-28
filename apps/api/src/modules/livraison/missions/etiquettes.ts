import { randomInt } from 'node:crypto';

import type { Prisma } from '@dropp/database';

/** Sans 0/O, 1/I/L : lisible et saisissable à la main sous un mauvais éclairage. */
const ALPHABET = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

/** Contenu d'une étiquette QR : « DRP-XXXXXX » (31⁶ ≈ 900 millions). */
export function nouveauCodeEtiquette(): string {
  let code = '';
  for (let i = 0; i < 6; i++) code += ALPHABET[randomInt(ALPHABET.length)];
  return `DRP-${code}`;
}

/** Code de remise à 4 chiffres, donné par le client au livreur. */
export function nouveauCodeRemise(): string {
  return randomInt(10_000).toString().padStart(4, '0');
}

/** Saisie manuelle tolérante : « drp xk3 9pq » → « DRP-XK39PQ ». */
export function normaliserCodeEtiquette(saisie: string): string {
  const brut = saisie.toUpperCase().replace(/[^0-9A-Z]/g, '');
  const corps = brut.startsWith('DRP') ? brut.slice(3) : brut;
  return `DRP-${corps}`;
}

/**
 * Appelé dans la transaction où un vendeur confirme sa vente : crée la
 * mission de la commande si besoin (hub par défaut, code de remise), puis
 * une étiquette par ligne de la vente. Idempotent.
 */
export async function preparerLivraison(
  tx: Prisma.TransactionClient,
  commandeId: string,
  sousCommandeId: string,
): Promise<void> {
  let mission = await tx.mission.findUnique({
    where: { commandeId },
    select: { id: true, statut: true },
  });
  if (!mission) {
    const hub = await tx.hub.findFirst({
      where: { actif: true },
      orderBy: { dateCreation: 'asc' },
      select: { id: true },
    });
    if (!hub) throw new Error('Aucun hub actif : impossible de préparer la livraison.');
    mission = await tx.mission.create({
      data: { commandeId, hubId: hub.id, codeRemise: nouveauCodeRemise() },
      select: { id: true, statut: true },
    });
  }

  const lignes = await tx.ligneSousCommande.findMany({
    where: { articleCommandeId: sousCommandeId, etiquette: null },
    select: { id: true },
  });
  for (const ligne of lignes) {
    await tx.etiquetteColis.create({
      data: {
        missionId: mission.id,
        sousCommandeId,
        ligneId: ligne.id,
        code: nouveauCodeEtiquette(),
      },
    });
  }

  // Une vente confirmée après le passage au hub relance la collecte.
  if (lignes.length > 0 && (mission.statut === 'AU_HUB' || mission.statut === 'EN_REMISE')) {
    await tx.mission.update({
      where: { id: mission.id },
      data: { statut: 'EN_COLLECTE' },
    });
  }
}
