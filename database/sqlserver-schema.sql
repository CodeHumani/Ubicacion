-- Script SQL para SQL Server
-- Base de datos: gps_tracker_db

-- Crear la base de datos
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'gps_tracker_db')
BEGIN
    CREATE DATABASE gps_tracker_db;
    PRINT '✅ Base de datos gps_tracker_db creada exitosamente';
END
ELSE
BEGIN
    PRINT 'ℹ️  La base de datos gps_tracker_db ya existe';
END
GO

-- Usar la base de datos
USE gps_tracker_db;
GO

-- Crear la tabla gps_data
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[gps_data]') AND type in (N'U'))
BEGIN
    CREATE TABLE gps_data (
        id INT IDENTITY(1,1) PRIMARY KEY,
        latitud DECIMAL(10, 8) NOT NULL,
        longitud DECIMAL(11, 8) NOT NULL,
        velocidad DECIMAL(5, 2) NULL,
        nivelSenal INT NULL CHECK (nivelSenal >= 0 AND nivelSenal <= 100),
        fecha DATETIME2 NOT NULL DEFAULT GETDATE(),
        hora TIME NULL,
        fechaRegistro DATETIME2 NOT NULL DEFAULT GETDATE(),
        deviceId VARCHAR(100) NULL
    );
    
    PRINT '✅ Tabla gps_data creada exitosamente';
END
GO

-- Crear índices para mejorar el rendimiento
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_gps_data_fecha')
BEGIN
    CREATE INDEX idx_gps_data_fecha ON gps_data(fecha DESC);
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_gps_data_device_id')
BEGIN
    CREATE INDEX idx_gps_data_device_id ON gps_data(deviceId);
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_gps_data_fecha_registro')
BEGIN
    CREATE INDEX idx_gps_data_fecha_registro ON gps_data(fechaRegistro DESC);
END
GO

-- Agregar comentarios extendidos
EXEC sp_addextendedproperty 
    @name = N'MS_Description', @value = 'Tabla para almacenar datos de rastreo GPS',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'gps_data';
GO

-- Vista para consultar datos recientes
IF EXISTS (SELECT * FROM sys.views WHERE name = 'v_gps_data_recientes')
    DROP VIEW v_gps_data_recientes;
GO

CREATE VIEW v_gps_data_recientes AS
SELECT TOP 1000
    id,
    latitud,
    longitud,
    velocidad,
    nivelSenal,
    fecha,
    hora,
    fechaRegistro,
    deviceId
FROM gps_data
ORDER BY fechaRegistro DESC;
GO

-- Procedimiento almacenado para obtener estadísticas
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'sp_estadisticas_gps')
    DROP PROCEDURE sp_estadisticas_gps;
GO

CREATE PROCEDURE sp_estadisticas_gps
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        COUNT(*) AS totalRegistros,
        ROUND(AVG(CAST(velocidad AS FLOAT)), 2) AS velocidadPromedio,
        ROUND(AVG(CAST(nivelSenal AS FLOAT)), 2) AS senalPromedio,
        MAX(velocidad) AS velocidadMaxima,
        MAX(fechaRegistro) AS ultimoRegistro
    FROM gps_data;
END
GO

-- Insertar datos de ejemplo
IF NOT EXISTS (SELECT * FROM gps_data)
BEGIN
    INSERT INTO gps_data (latitud, longitud, velocidad, nivelSenal, deviceId)
    VALUES 
        (4.6097100, -74.0817500, 45.5, 85, 'DEVICE_001'),
        (4.6517100, -74.0737500, 60.2, 92, 'DEVICE_001'),
        (4.6687100, -74.0597500, 35.8, 78, 'DEVICE_002');
    
    PRINT '✅ Datos de ejemplo insertados';
END
GO

-- Mostrar estadísticas
EXEC sp_estadisticas_gps;
GO

PRINT '✅ Base de datos SQL Server configurada exitosamente';
GO
