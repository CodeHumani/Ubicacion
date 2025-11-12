const { Client } = require('pg');
require('dotenv').config();

async function createPostgresDatabase() {
  const dbName = process.env.POSTGRES_DATABASE || 'gps_tracker_db';
  const client = new Client({
    host: process.env.POSTGRES_HOST || 'localhost',
    port: parseInt(process.env.POSTGRES_PORT || '5432'),
    user: process.env.POSTGRES_USER || 'postgres',
    password: process.env.POSTGRES_PASSWORD || 'postgres',
    database: 'postgres',
  });
  try {
    await client.connect();
    console.log('✅ Conectado a PostgreSQL');
    const result = await client.query(
      `SELECT 1 FROM pg_database WHERE datname = $1`,
      [dbName]
    );
    if (result.rows.length === 0) {
      await client.query(`CREATE DATABASE ${dbName}`);
      console.log(`✅ Base de datos '${dbName}' creada exitosamente`);
    } else {
      console.log(`ℹ️  La base de datos '${dbName}' ya existe`);
    }
    await client.end();
    console.log('✅ Proceso completado');
  } catch (error) {
    console.error('❌ Error al crear la base de datos:', error.message);
    process.exit(1);
  }
}

createPostgresDatabase();