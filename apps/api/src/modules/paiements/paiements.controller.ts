import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Req,
  UnauthorizedException,
  type RawBodyRequest,
} from '@nestjs/common';
import type { Request } from 'express';

import { RequiertIdempotenceKey } from '../../infrastructure/idempotence/idempotence.decorator.js';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import { Client } from '../auth/decorators/profils.decorator.js';
import { Public } from '../auth/decorators/public.decorator.js';
import type { UtilisateurConnecte } from '../auth/types/utilisateur-connecte.js';
import { InitierPaiementDto } from './dto/paiement.dto.js';
import { PaiementsService } from './paiements.service.js';

@Controller()
export class PaiementsController {
  constructor(private readonly paiements: PaiementsService) {}

  /**
   * Lance le paiement Mobile Money de la commande (demande USSD au numéro,
   * ou page Orange Money à ouvrir : `paiement.urlPaiement`). Relancer avec un
   * autre numéro ou moyen remplace la demande précédente.
   */
  @RequiertIdempotenceKey()
  @Client()
  @Post('commandes/:id/paiement')
  @HttpCode(HttpStatus.OK)
  initier(
    @CurrentUser() utilisateur: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: InitierPaiementDto,
  ) {
    return this.paiements.initier(utilisateur.id, id, dto.moyen, dto.telephone);
  }

  /** À interroger toutes les quelques secondes pendant la validation. */
  @Client()
  @Get('commandes/:id/paiement')
  etat(
    @CurrentUser() utilisateur: UtilisateurConnecte,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.paiements.etat(utilisateur.id, id);
  }

  /**
   * Webhook SasPay (URL à déclarer dans son tableau de bord). La signature
   * est vérifiée sur le corps brut ; 401 si elle est invalide, pour que
   * SasPay le signale dans ses journaux.
   */
  @Public()
  @Post('paiements/webhooks/saspay')
  @HttpCode(HttpStatus.OK)
  async webhookSaspay(
    @Req() requete: RawBodyRequest<Request>,
    @Headers() entetes: Record<string, string | string[] | undefined>,
  ) {
    const corps = requete.rawBody;
    if (!corps || !(await this.paiements.recevoirWebhook(corps, entetes))) {
      throw new UnauthorizedException('Notification refusée.');
    }
    return { recu: true };
  }
}
