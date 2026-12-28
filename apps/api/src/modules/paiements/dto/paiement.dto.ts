import { Transform } from 'class-transformer';
import { IsEnum, IsString, Matches } from 'class-validator';

import { MoyenPaiement } from '@dropp/database';

/** Numéro mobile camerounais : +2376XXXXXXXX (9 chiffres après 237). */
export const TELEPHONE_CM = /^\+2376\d{8}$/;

/** « 6 90 12 34 56 », « 690123456 », « 00237… » → « +237690123456 ». */
export function normaliserTelephoneCm(valeur: unknown): unknown {
  if (typeof valeur !== 'string') return valeur;
  let chiffres = valeur.replace(/[\s.()-]/g, '');
  if (chiffres.startsWith('00')) chiffres = `+${chiffres.slice(2)}`;
  if (/^6\d{8}$/.test(chiffres)) chiffres = `+237${chiffres}`;
  if (/^2376\d{8}$/.test(chiffres)) chiffres = `+${chiffres}`;
  return chiffres;
}

export class InitierPaiementDto {
  @IsEnum(MoyenPaiement)
  moyen!: MoyenPaiement;

  @IsString()
  @Transform(({ value }) => normaliserTelephoneCm(value))
  @Matches(TELEPHONE_CM, { message: 'Numéro Mobile Money camerounais invalide.' })
  telephone!: string;
}
