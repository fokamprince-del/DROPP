import { Controller, Get, ParseUUIDPipe, Query } from '@nestjs/common';

import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import { Client } from '../auth/decorators/profils.decorator.js';
import { Public } from '../auth/decorators/public.decorator.js';
import type { UtilisateurConnecte } from '../auth/types/utilisateur-connecte.js';
import { FraisLivraisonService } from './frais-livraison.service.js';

@Controller('livraison')
export class LivraisonController {
  constructor(private readonly frais: FraisLivraisonService) {}

  /** Zones desservies (quartiers de Douala en V1) et leur supplément. */
  @Public()
  @Get('zones')
  zones() {
    return this.frais.zones();
  }

  /** Frais par boutique du panier actif pour une zone, et total à payer. */
  @Client()
  @Get('estimation')
  estimer(
    @CurrentUser() utilisateur: UtilisateurConnecte,
    @Query('zoneId', ParseUUIDPipe) zoneId: string,
  ) {
    return this.frais.estimer(utilisateur.id, zoneId);
  }
}
