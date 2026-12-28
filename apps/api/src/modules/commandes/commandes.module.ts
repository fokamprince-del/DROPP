import { Module } from '@nestjs/common';
import { PrismaModule } from '../../infrastructure/database/prisma.module.js';
import { QueueModule } from '../../infrastructure/queue/queue.module.js';
import { CommandeExpirationProcessor } from './commande-expiration.processor.js';
import {
  ArgentVendeurController,
  CommandeController,
  VentesController,
} from './commande.controller.js';
import { CommandeService } from './commande.service.js';
import { AdminCommandesController } from './admin-commandes.controller.js';
import { AdminCommandesService } from './admin-commandes.service.js';
import { ParametresModule } from '../parametres/parametres.module.js';
import { LivraisonModule } from '../livraison/livraison.module.js';

@Module({
  imports: [PrismaModule, QueueModule, ParametresModule, LivraisonModule],
  controllers: [CommandeController, VentesController, ArgentVendeurController, AdminCommandesController],
  providers: [CommandeService, CommandeExpirationProcessor, AdminCommandesService],
  exports: [CommandeService],
})
export class CommandesModule {}
