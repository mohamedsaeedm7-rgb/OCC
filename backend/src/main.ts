import { NestFactory } from '@nestjs/core';
import { ValidationPipe, VersioningType } from '@nestjs/common';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { ConfigService } from '@nestjs/config';
import * as compression from 'compression';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { LoggingInterceptor } from './common/interceptors/logging.interceptor';
import { TransformInterceptor } from './common/interceptors/transform.interceptor';
import * as Sentry from '@sentry/node';

async function bootstrap() {
  const app = await NestFactory.create(AppModule, {
    logger: ['error', 'warn', 'log', 'debug', 'verbose'],
  });

  const configService = app.get(ConfigService);

  // Security
  app.use(helmet());
  app.enableCors({
    origin: configService.get('CORS_ORIGIN', '*'),
    credentials: true,
  });

  // Compression
  app.use(compression());

  // Global pipes
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: {
        enableImplicitConversion: true,
      },
    }),
  );

  // Global interceptors
  app.useGlobalInterceptors(
    new LoggingInterceptor(),
    new TransformInterceptor(),
  );

  // API versioning
  app.enableVersioning({
    type: VersioningType.URI,
    defaultVersion: '1',
  });

  // Global prefix
  app.setGlobalPrefix('api');

  // Sentry
  if (configService.get('SENTRY_DSN')) {
    Sentry.init({
      dsn: configService.get('SENTRY_DSN'),
      environment: configService.get('NODE_ENV'),
      tracesSampleRate: 0.1,
    });
  }

  // Swagger / OpenAPI
  const config = new DocumentBuilder()
    .setTitle('OCC-CMS Platform API')
    .setDescription(
      'Operations Control Center & Crew Management System - Enterprise Aviation Platform',
    )
    .setVersion('1.0')
    .addBearerAuth()
    .addTag('flights', 'Flight operations and monitoring')
    .addTag('crew', 'Crew member management')
    .addTag('pairings', 'Pairing generation and rostering')
    .addTag('roster', 'Roster assignments and swaps')
    .addTag('legality', 'Legal rule validation')
    .addTag('disruptions', 'Incident and recovery management')
    .addTag('notifications', 'Multi-channel notifications')
    .addTag('integrations', 'External system integrations')
    .addTag('auth', 'Authentication and authorization')
    .addServer('http://localhost:3001', 'Local development')
    .addServer('https://api.occ-cms.example.com', 'Production')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api/docs', app, document, {
    swaggerOptions: {
      persistAuthorization: true,
      tagsSorter: 'alpha',
      operationsSorter: 'alpha',
    },
  });

  // Export OpenAPI spec as JSON
  const fs = require('fs');
  const path = require('path');
  fs.writeFileSync(
    path.join(__dirname, '../../docs/api/openapi.json'),
    JSON.stringify(document, null, 2),
  );

  const port = configService.get('PORT', 3001);
  await app.listen(port);

  console.log(`
    ╔═══════════════════════════════════════════════════════╗
    ║                                                       ║
    ║   OCC-CMS Platform API Server                         ║
    ║   Operations Control Center & Crew Management         ║
    ║                                                       ║
    ║   🚀 Server running on: http://localhost:${port}       ║
    ║   📚 API Docs: http://localhost:${port}/api/docs      ║
    ║   🔧 Environment: ${configService.get('NODE_ENV')}    ║
    ║                                                       ║
    ╚═══════════════════════════════════════════════════════╝
  `);
}

bootstrap();
