import { type ArgumentsHost, Catch, HttpException } from '@nestjs/common';
import { BaseExceptionFilter } from '@nestjs/core';

import { signalerErreur } from '../../instrument.js';

/**
 * Filet global : signale à Sentry les erreurs serveur (500 et plus, et
 * toute erreur qui n'est pas une HttpException), puis laisse Nest répondre
 * comme d'habitude. Les 4xx (validation, droits, conflits) ne sont pas
 * signalées : elles font partie du fonctionnement normal.
 */
@Catch()
export class ErreursServeurFilter extends BaseExceptionFilter {
  override catch(exception: unknown, host: ArgumentsHost): void {
    const statut = exception instanceof HttpException ? exception.getStatus() : 500;
    if (statut >= 500) {
      const requete = host.getType() === 'http' ? host.switchToHttp().getRequest<{ method?: string; route?: { path?: string } }>() : undefined;
      signalerErreur(exception, {
        statut,
        route: requete ? `${requete.method} ${requete.route?.path ?? ''}` : host.getType(),
      });
    }
    super.catch(exception, host);
  }
}
