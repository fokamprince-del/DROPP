import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseEnumPipe,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';

import { StatutVersement } from '@dropp/database';
import { CurrentUser } from '../../auth/decorators/current-user.decorator.js';
import { Admin } from '../../auth/decorators/profils.decorator.js';
import type { UtilisateurConnecte } from '../../auth/types/utilisateur-connecte.js';
import { CloturerVersementDto, CreerVersementDto } from './versements.dto.js';
import { VersementsService } from './versements.service.js';

/** Argent sortant, déclenché à la main depuis l'admin web. */
@Admin('SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')
@Controller('admin/versements')
export class VersementsController {
  constructor(private readonly versements: VersementsService) {}

  @Get('a-faire')
  aFaire() {
    return this.versements.aFaire();
  }

  @Get()
  lister(
    @Query('statut', new ParseEnumPipe(StatutVersement, { optional: true })) statut?: StatutVersement,
    @Query('page', new ParseIntPipe({ optional: true })) page = 1,
    @Query('limite', new ParseIntPipe({ optional: true })) limite = 20,
  ) {
    return this.versements.lister(statut, Math.max(page, 1), Math.min(Math.max(limite, 1), 100));
  }

  @Post()
  creer(@CurrentUser() u: UtilisateurConnecte, @Body() dto: CreerVersementDto) {
    return this.versements.creer(u.id, dto);
  }

  @Post(':id/relancer')
  @HttpCode(HttpStatus.OK)
  relancer(@CurrentUser() u: UtilisateurConnecte, @Param('id', ParseUUIDPipe) id: string) {
    return this.versements.relancer(u.id, id);
  }

  @Post(':id/cloturer')
  @HttpCode(HttpStatus.OK)
  cloturer(
    @CurrentUser() u: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CloturerVersementDto,
  ) {
    return this.versements.cloturer(u.id, id, dto.effectue, dto.note);
  }
}
