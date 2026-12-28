import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';

import { PrismaService } from '../../../infrastructure/database/prisma.service.js';
import { CLE_PROFIL_LIVREUR } from '../decorators/profil-livreur.decorator.js';
import type { UtilisateurConnecte } from '../types/utilisateur-connecte.js';

/** Profil livreur ACTIF requis. Relit la base : une suspension prend effet aussitôt. */
@Injectable()
export class ProfilLivreurGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const requis = this.reflector.getAllAndOverride<boolean | undefined>(
      CLE_PROFIL_LIVREUR,
      [context.getHandler(), context.getClass()],
    );
    if (!requis) return true;

    const utilisateur = context.switchToHttp().getRequest<Request>().user as
      | UtilisateurConnecte
      | undefined;
    const livreur =
      utilisateur &&
      (await this.prisma.livreur.findUnique({
        where: { id: utilisateur.id },
        select: { statut: true },
      }));
    if (livreur?.statut !== 'ACTIF') {
      throw new ForbiddenException('Profil livreur actif requis.');
    }
    return true;
  }
}
