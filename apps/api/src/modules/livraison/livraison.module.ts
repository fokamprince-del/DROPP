import { Module } from '@nestjs/common';

import { PrismaModule } from '../../infrastructure/database/prisma.module.js';
import { ParametresModule } from '../parametres/parametres.module.js';
import { FraisLivraisonService } from './frais-livraison.service.js';
import { LivraisonController } from './livraison.controller.js';
import { AdminLivraisonService } from './missions/admin-livraison.service.js';
import {
  AdminLivraisonController,
  LivreurController,
  ProblemeCommandeController,
} from './missions/missions.controller.js';
import { MissionsService } from './missions/missions.service.js';

/**
 * Livraison V1 : zones et barème, missions (une par commande), étiquettes QR
 * par article, 3 scans, code de remise, gains livreur, attribution admin.
 */
@Module({
  imports: [PrismaModule, ParametresModule],
  controllers: [
    LivraisonController,
    LivreurController,
    ProblemeCommandeController,
    AdminLivraisonController,
  ],
  providers: [FraisLivraisonService, MissionsService, AdminLivraisonService],
  exports: [FraisLivraisonService, MissionsService],
})
export class LivraisonModule {}
