import { Transform, Type } from 'class-transformer';
import {
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  ValidateNested,
} from 'class-validator';

/** Créneaux de livraison proposés au client (V1 : même jour ou lendemain). */
export const CRENEAUX_LIVRAISON = ['MATIN', 'APRES_MIDI', 'SOIR'] as const;
export type CreneauLivraison = (typeof CRENEAUX_LIVRAISON)[number];

const nettoyer = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

export class AdresseCommandeDto {
  /** Repère précis : rue, immeuble, carrefour… */
  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  @Transform(nettoyer)
  lieu!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  @Transform(nettoyer)
  indications?: string;
}

export class PasserCommandeDto {
  @IsUUID()
  zoneId!: string;

  @ValidateNested()
  @Type(() => AdresseCommandeDto)
  adresse!: AdresseCommandeDto;

  @IsIn(CRENEAUX_LIVRAISON)
  creneau!: CreneauLivraison;
}

export class RefuserVenteDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(500)
  @Transform(nettoyer)
  motif!: string;
}
