import {
  Controller,
  Get,
  Param,
  ParseEnumPipe,
  ParseIntPipe,
  ParseUUIDPipe,
  Query,
} from '@nestjs/common';

import { StatutCommande } from '@dropp/database';
import { Admin } from '../auth/decorators/profils.decorator.js';
import { AdminCommandesService } from './admin-commandes.service.js';

/** Commandes vues par l'équipe (lecture). */
@Admin('SUPER_ADMIN', 'GESTIONNAIRE_FINANCIER')
@Controller('admin/commandes')
export class AdminCommandesController {
  constructor(private readonly commandes: AdminCommandesService) {}

  @Get()
  lister(
    @Query('statut', new ParseEnumPipe(StatutCommande, { optional: true })) statut?: StatutCommande,
    @Query('recherche') recherche?: string,
    @Query('page', new ParseIntPipe({ optional: true })) page = 1,
    @Query('limite', new ParseIntPipe({ optional: true })) limite = 20,
  ) {
    return this.commandes.lister({
      statut,
      recherche: typeof recherche === 'string' ? recherche.trim().slice(0, 100) : undefined,
      page: Math.max(page, 1),
      limite: Math.min(Math.max(limite, 1), 100),
    });
  }

  @Get(':id')
  detail(@Param('id', ParseUUIDPipe) id: string) {
    return this.commandes.detail(id);
  }
}
