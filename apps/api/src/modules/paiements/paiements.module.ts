import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { PrismaModule } from '../../infrastructure/database/prisma.module.js';
import { CommandesModule } from '../commandes/commandes.module.js';
import { DRIVER_PAIEMENT, type DriverPaiement } from './drivers/driver-paiement.contract.js';
import { SaspayDriver, type ConfigSaspay } from './drivers/saspay.driver.js';
import { SimulateurDriver } from './drivers/simulateur.driver.js';
import { PaiementsController } from './paiements.controller.js';
import { PaiementsService } from './paiements.service.js';
import { VersementsController } from './versements/versements.controller.js';
import { VersementsService } from './versements/versements.service.js';

/** PAIEMENT_DRIVER=saspay → SasPay (MTN + Orange), sinon simulateur (dev). */
@Module({
  imports: [PrismaModule, CommandesModule],
  controllers: [PaiementsController, VersementsController],
  providers: [
    PaiementsService,
    VersementsService,
    {
      provide: DRIVER_PAIEMENT,
      inject: [ConfigService],
      useFactory: (config: ConfigService): DriverPaiement => {
        if (config.get<string>('paiement.driver') === 'saspay') {
          return new SaspayDriver(config.getOrThrow<ConfigSaspay>('paiement.saspay'));
        }
        if (config.get<string>('app.environment') === 'production') {
          throw new Error('PAIEMENT_DRIVER=simulateur interdit en production.');
        }
        new Logger('PaiementsModule').warn(
          'Paiement SIMULÉ actif : aucun argent ne circule (numéro finissant par 000 = échec).',
        );
        return new SimulateurDriver();
      },
    },
  ],
})
export class PaiementsModule {}
