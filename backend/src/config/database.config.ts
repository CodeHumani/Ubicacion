import { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { GpsData } from '../gps-data/entities/gps-data.entity';

export function getDatabaseConfig(): TypeOrmModuleOptions {
  const dbType = process.env.DB_TYPE || 'postgresql';
  if (dbType === 'postgresql') {
    return {
      type: 'postgres',
      host: process.env.POSTGRES_HOST || 'localhost',
      port: parseInt(process.env.POSTGRES_PORT || '5432'),
      username: process.env.POSTGRES_USER || 'postgres',
      password: process.env.POSTGRES_PASSWORD || 'postgres',
      database: process.env.POSTGRES_DATABASE || 'gps_tracker_db',
      entities: [GpsData],
      synchronize: true,
      logging: process.env.NODE_ENV === 'development',
    };
  } else if (dbType === 'sqlserver') {
    return {
      type: 'mssql',
      host: process.env.SQLSERVER_HOST || 'localhost',
      port: parseInt(process.env.SQLSERVER_PORT || '1433'),
      username: process.env.SQLSERVER_USER || 'sa',
      password: process.env.SQLSERVER_PASSWORD || 'YourStrong@Password',
      database: process.env.SQLSERVER_DATABASE || 'gps_tracker_db',
      entities: [GpsData],
      synchronize: true,
      logging: process.env.NODE_ENV === 'development',
      options: {
        encrypt: process.env.SQLSERVER_ENCRYPT === 'true',
        trustServerCertificate: process.env.SQLSERVER_TRUST_SERVER_CERTIFICATE === 'true',
      },
    };
  }
  throw new Error(`Tipo de base de datos no soportado: ${dbType}`);
}