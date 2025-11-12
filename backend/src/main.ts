import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  
  // Habilitar CORS para la app móvil
  app.enableCors({
    origin: '*',
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE',
    credentials: true,
  });

  // Validación global
  app.useGlobalPipes(new ValidationPipe({
    whitelist: true,
    transform: true,
  }));

  const port = process.env.PORT || 3000;
  await app.listen(port);
  
  console.log(`\n🚀 Servidor GPS Tracker corriendo en http://localhost:${port}`);
  console.log(`📊 Base de datos: ${process.env.DB_TYPE?.toUpperCase()}`);
  console.log(`\n📡 Endpoints disponibles:`);
  console.log(`   POST   http://localhost:${port}/gps-data`);
  console.log(`   GET    http://localhost:${port}/gps-data`);
  console.log(`   GET    http://localhost:${port}/gps-data/:id`);
}

bootstrap();

