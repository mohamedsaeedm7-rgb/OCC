import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { EventEmitterModule } from '@nestjs/event-emitter';
import { ScheduleModule } from '@nestjs/schedule';
import { CacheModule } from '@nestjs/cache-manager';
import { GraphQLModule } from '@nestjs/graphql';
import { ApolloDriver, ApolloDriverConfig } from '@nestjs/apollo';
import { join } from 'path';

// Core modules
// import { PrismaModule } from './common/prisma/prisma.module';
// import { AuthModule } from './modules/auth/auth.module';
// import { FlightsModule } from './modules/flights/flights.module';
// import { CrewModule } from './modules/crew/crew.module';
// import { PairingsModule } from './modules/pairings/pairings.module';
// import { RosterModule } from './modules/roster/roster.module';
// import { LegalityModule } from './modules/legality/legality.module';
// import { DisruptionsModule } from './modules/disruptions/disruptions.module';
// import { NotificationsModule } from './modules/notifications/notifications.module';
// import { IntegrationsModule } from './modules/integrations/integrations.module';
// import { AnalyticsModule } from './modules/analytics/analytics.module';
// import { WebsocketModule } from './modules/websocket/websocket.module';

// Configuration
import configuration from './config/configuration';
import { validationSchema } from './config/validation.schema';

@Module({
  imports: [
    // Configuration
    ConfigModule.forRoot({
      isGlobal: true,
      load: [configuration],
      validationSchema,
      validationOptions: {
        allowUnknown: true,
        abortEarly: false,
      },
    }),

    // Cache (Redis)
    CacheModule.register({
      isGlobal: true,
      ttl: 300, // 5 minutes default
      max: 1000,
    }),

    // Event Emitter
    EventEmitterModule.forRoot({
      wildcard: true,
      delimiter: '.',
      newListener: false,
      removeListener: false,
      maxListeners: 20,
      verboseMemoryLeak: true,
      ignoreErrors: false,
    }),

    // Scheduler
    ScheduleModule.forRoot(),

    // GraphQL (Optional) - Commented out until modules with resolvers are added
    // GraphQLModule.forRoot<ApolloDriverConfig>({
    //   driver: ApolloDriver,
    //   autoSchemaFile: join(process.cwd(), 'src/schema.gql'),
    //   sortSchema: true,
    //   playground: process.env.NODE_ENV !== 'production',
    //   context: ({ req, res }) => ({ req, res }),
    // }),

    // Core modules
    // PrismaModule, // Commented out until Prisma schema is set up
    // AuthModule,
    // FlightsModule, // Commented out (depends on PrismaModule)
    // CrewModule,
    // PairingsModule,
    // RosterModule,
    // LegalityModule,
    // DisruptionsModule,
    // NotificationsModule,
    // IntegrationsModule,
    // AnalyticsModule,
    // WebsocketModule,
  ],
})
export class AppModule {}
