import { Transform } from 'class-transformer';
import {
  IsBoolean,
  IsEnum,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  ValidateIf,
} from 'class-validator';

import { MoyenPaiement, TypeVersement } from '@dropp/database';

const rogner = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

export class CreerVersementDto {
  @IsEnum(TypeVersement)
  type!: TypeVersement;

  /** Séquestre (VENDEUR), mission (LIVREUR) ou remboursement (REMBOURSEMENT). */
  @IsUUID()
  sourceId!: string;

  /** Opérateur du bénéficiaire, si celui déduit du numéro est faux. */
  @IsOptional()
  @IsEnum(MoyenPaiement)
  moyen?: MoyenPaiement;

  /** true : déjà payé hors de l'API, on enregistre seulement. */
  @IsOptional()
  @IsBoolean()
  manuel?: boolean;

  /** Référence du paiement manuel (obligatoire dans ce cas). */
  @ValidateIf((o: CreerVersementDto) => o.manuel === true || o.note !== undefined)
  @IsString()
  @Transform(rogner)
  @Length(3, 300)
  note?: string;
}

export class CloturerVersementDto {
  /** true : l'argent est bien parti. false : il n'est pas parti. */
  @IsBoolean()
  effectue!: boolean;

  @IsString()
  @Transform(rogner)
  @Length(3, 300)
  note!: string;
}
