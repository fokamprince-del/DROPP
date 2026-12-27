import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseBoolPipe,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ArrayMaxSize, ArrayMinSize, IsUUID } from 'class-validator';

import { CurrentUser } from '../../auth/decorators/current-user.decorator.js';
import { Admin, Client, Livreur } from '../../auth/decorators/profils.decorator.js';
import type { UtilisateurConnecte } from '../../auth/types/utilisateur-connecte.js';
import { AdminLivraisonService } from './admin-livraison.service.js';
import {
  AttribuerMissionDto,
  CreerLivreurDto,
  FiltreMissionsDto,
  RemiseDto,
  ScannerDto,
  SignalerProblemeDto,
} from './missions.dto.js';
import { MissionsService } from './missions.service.js';

/** App livreur : missions du jour, tournée, 3 scans, code de remise, gains. */
@Livreur()
@Controller('livreur')
export class LivreurController {
  constructor(private readonly missions: MissionsService) {}

  @Get('missions')
  missionsDuJour(@CurrentUser() u: UtilisateurConnecte) {
    return this.missions.missionsDuJour(u.id);
  }

  @Get('missions/:id')
  mission(@CurrentUser() u: UtilisateurConnecte, @Param('id', ParseUUIDPipe) id: string) {
    return this.missions.mission(u.id, id);
  }

  @Post('scans')
  @HttpCode(HttpStatus.OK)
  scanner(@CurrentUser() u: UtilisateurConnecte, @Body() dto: ScannerDto) {
    return this.missions.scanner(u.id, dto.code, dto.etape);
  }

  @Post('missions/:id/remise')
  @HttpCode(HttpStatus.OK)
  remettre(
    @CurrentUser() u: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: RemiseDto,
  ) {
    return this.missions.remettre(u.id, id, dto.code);
  }

  @Get('gains')
  gains(@CurrentUser() u: UtilisateurConnecte) {
    return this.missions.gains(u.id);
  }
}

/** « Signaler un problème » sur une commande (litige simple en V1). */
@Controller('commandes')
export class ProblemeCommandeController {
  constructor(private readonly missions: MissionsService) {}

  @Client()
  @Post(':id/probleme')
  signaler(
    @CurrentUser() u: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: SignalerProblemeDto,
  ) {
    return this.missions.signalerProbleme(u.id, id, dto);
  }
}

class VerserGainsDto {
  @IsUUID('all', { each: true })
  @ArrayMinSize(1)
  @ArrayMaxSize(200)
  missionIds!: string[];
}

const borne = (v: number, min: number, max: number) => Math.min(Math.max(v, min), max);

/** Livraison côté équipe (admin web). */
@Controller('admin')
export class AdminLivraisonController {
  constructor(private readonly admin: AdminLivraisonService) {}

  @Admin('SUPER_ADMIN')
  @Post('livreurs')
  creerLivreur(@CurrentUser() u: UtilisateurConnecte, @Body() dto: CreerLivreurDto) {
    return this.admin.creerLivreur(u.id, dto.telephone);
  }

  @Admin('SUPER_ADMIN')
  @Post('livreurs/:id/suspension')
  @HttpCode(HttpStatus.OK)
  suspendre(
    @CurrentUser() u: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Query('active', ParseBoolPipe) active: boolean,
  ) {
    return this.admin.suspendreLivreur(u.id, id, active);
  }

  @Admin('SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')
  @Get('livreurs')
  livreurs() {
    return this.admin.listerLivreurs();
  }

  @Admin('SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')
  @Get('missions')
  listerMissions(
    @Query() filtre: FiltreMissionsDto,
    @Query('page', new ParseIntPipe({ optional: true })) page = 1,
    @Query('limite', new ParseIntPipe({ optional: true })) limite = 20,
  ) {
    return this.admin.listerMissions(filtre.statut, borne(page, 1, 10_000), borne(limite, 1, 100));
  }

  @Admin('SUPER_ADMIN')
  @Post('missions/:id/attribuer')
  @HttpCode(HttpStatus.OK)
  attribuer(
    @CurrentUser() u: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AttribuerMissionDto,
  ) {
    return this.admin.attribuer(u.id, id, dto.livreurId);
  }

  @Admin('SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')
  @Post('missions/gains-verses')
  @HttpCode(HttpStatus.OK)
  verser(@CurrentUser() u: UtilisateurConnecte, @Body() dto: VerserGainsDto) {
    return this.admin.marquerGainsVerses(u.id, dto.missionIds);
  }
}
