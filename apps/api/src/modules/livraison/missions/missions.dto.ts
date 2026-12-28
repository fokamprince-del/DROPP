import { Transform } from 'class-transformer';
import {
  IsBoolean,
  IsEnum,
  IsIn,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
} from 'class-validator';

import { EtapeScan, StatutMission } from '@dropp/database';
import { normaliserTelephoneCm, TELEPHONE_CM } from '../../paiements/dto/paiement.dto.js';

export class ScannerDto {
  /** Contenu du QR ou saisie manuelle (« DRP-XK39PQ », casse et tirets libres). */
  @IsString()
  @Length(6, 20)
  code!: string;

  @IsEnum(EtapeScan)
  etape!: EtapeScan;
}

export class RemiseDto {
  @IsString()
  @Matches(/^\d{4}$/, { message: 'Le code de remise a 4 chiffres.' })
  code!: string;
}

export const MOTIFS_PROBLEME = [
  'ARTICLE_MANQUANT',
  'ARTICLE_ENDOMMAGE',
  'NON_CONFORME',
  'NON_RECU',
  'AUTRE',
] as const;

export class SignalerProblemeDto {
  @IsUUID()
  sousCommandeId!: string;

  @IsIn(MOTIFS_PROBLEME)
  motif!: (typeof MOTIFS_PROBLEME)[number];

  @IsString()
  @Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value))
  @Length(10, 1000, { message: 'Décris le problème en 10 à 1000 caractères.' })
  description!: string;
}

export class CreerLivreurDto {
  /** Téléphone du compte DROPP existant (vérifié) à passer livreur. */
  @IsString()
  @Transform(({ value }) => normaliserTelephoneCm(value))
  @Matches(TELEPHONE_CM, { message: 'Numéro camerounais invalide.' })
  telephone!: string;
}

export class ServiceLivreurDto {
  @IsBoolean()
  enService!: boolean;
}

export class AttribuerMissionDto {
  @IsUUID()
  livreurId!: string;
}

export class FiltreMissionsDto {
  @IsOptional()
  @IsEnum(StatutMission)
  statut?: StatutMission;
}
