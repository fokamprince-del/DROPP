import { Module } from '@nestjs/common';

import { PrismaModule } from '../../infrastructure/database/prisma.module.js';
import { ParametresModule } from '../parametres/parametres.module.js';
import { FraisLivraisonService } from './frais-livraison.service.js';
import { LivraisonController } from './livraison.controller.js';

/**
 * Livraison V1 : zones et barème. Missions, étiquettes QR et scans arrivent
 * avec la semaine 3 (B07).
 */
@Module({
  imports: [PrismaModule, ParametresModule],
  controllers: [LivraisonController],
  providers: [FraisLivraisonService],
  exports: [FraisLivraisonService],
})
export class LivraisonModule {}
