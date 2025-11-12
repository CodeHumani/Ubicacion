const sql = require('mssql');
require('dotenv').config();

async function createSqlServerDatabase() {
  const dbName = process.env.SQLSERVER_DATABASE || 'gps_tracker_db';
  const config = {
    server: process.env.SQLSERVER_HOST || 'localhost',
    port: parseInt(process.env.SQLSERVER_PORT || '1433'),
    user: process.env.SQLSERVER_USER || 'sa',
    password: process.env.SQLSERVER_PASSWORD || 'YourStrong@Password',
    database: 'master',
    options: {
      encrypt: process.env.SQLSERVER_ENCRYPT === 'true',
      trustServerCertificate: process.env.SQLSERVER_TRUST_SERVER_CERTIFICATE === 'true',
      enableArithAbort: true,
    },
  };
  try {
    const pool = await sql.connect(config);
    console.log('✅ Conectado a SQL Server');
    const result = await pool.request().query(`
      SELECT database_id 
      FROM sys.databases 
      WHERE name = '${dbName}'
    `);
    if (result.recordset.length === 0) {
      await pool.request().query(`CREATE DATABASE ${dbName}`);
      console.log(`✅ Base de datos '${dbName}' creada exitosamente`);
    } else {
      console.log(`ℹ️  La base de datos '${dbName}' ya existe`);
    }
    await pool.close();
    console.log('✅ Proceso completado');
  } catch (error) {
    console.error('❌ Error al crear la base de datos:', error.message);
    console.error('\nAsegúrate de que:');
    console.error('1. SQL Server esté corriendo');
    console.error('2. Las credenciales en el archivo .env sean correctas');
    console.error('3. El usuario tenga permisos para crear bases de datos');
    process.exit(1);
  }
}

createSqlServerDatabase();
