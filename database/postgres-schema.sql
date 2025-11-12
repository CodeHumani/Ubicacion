-- Script SQL para PostgreSQL
-- Base de datos: gps_tracker_db

-- Crear la base de datos (ejecutar como superusuario)
CREATE DATABASE gps_tracker_db
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

-- Conectar a la base de datos
\c gps_tracker_db

-- Crear la tabla gps_data
CREATE TABLE IF NOT EXISTS gps_data (
    id SERIAL PRIMARY KEY,
    latitud DECIMAL(10, 8) NOT NULL,
    longitud DECIMAL(11, 8) NOT NULL,
    velocidad DECIMAL(5, 2),
    nivel_senal INTEGER CHECK (nivel_senal >= 0 AND nivel_senal <= 100),
    fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    hora TIME,
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    device_id VARCHAR(100)
);

-- Crear índices para mejorar el rendimiento
CREATE INDEX idx_gps_data_fecha ON gps_data(fecha DESC);
CREATE INDEX idx_gps_data_device_id ON gps_data(device_id);
CREATE INDEX idx_gps_data_fecha_registro ON gps_data(fecha_registro DESC);

-- Comentarios en las columnas
COMMENT ON TABLE gps_data IS 'Tabla para almacenar datos de rastreo GPS';
COMMENT ON COLUMN gps_data.id IS 'Identificador único del registro';
COMMENT ON COLUMN gps_data.latitud IS 'Latitud en grados decimales';
COMMENT ON COLUMN gps_data.longitud IS 'Longitud en grados decimales';
COMMENT ON COLUMN gps_data.velocidad IS 'Velocidad en km/h';
COMMENT ON COLUMN gps_data.nivel_senal IS 'Nivel de señal GPS (0-100)';
COMMENT ON COLUMN gps_data.fecha IS 'Fecha y hora del registro GPS';
COMMENT ON COLUMN gps_data.hora IS 'Hora del registro GPS';
COMMENT ON COLUMN gps_data.fecha_registro IS 'Fecha y hora de inserción en la BD';
COMMENT ON COLUMN gps_data.device_id IS 'Identificador del dispositivo móvil';

-- Vista para consultar datos recientes
CREATE OR REPLACE VIEW v_gps_data_recientes AS
SELECT 
    id,
    latitud,
    longitud,
    velocidad,
    nivel_senal AS "nivelSenal",
    fecha,
    hora,
    fecha_registro AS "fechaRegistro",
    device_id AS "deviceId"
FROM gps_data
ORDER BY fecha_registro DESC
LIMIT 1000;

-- Función para obtener estadísticas
CREATE OR REPLACE FUNCTION fn_estadisticas_gps()
RETURNS TABLE (
    total_registros BIGINT,
    velocidad_promedio NUMERIC,
    senal_promedio NUMERIC,
    velocidad_maxima NUMERIC,
    ultimo_registro TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(*)::BIGINT AS total_registros,
        ROUND(AVG(velocidad), 2) AS velocidad_promedio,
        ROUND(AVG(nivel_senal), 2) AS senal_promedio,
        MAX(velocidad) AS velocidad_maxima,
        MAX(fecha_registro) AS ultimo_registro
    FROM gps_data;
END;
$$ LANGUAGE plpgsql;

-- Insertar datos de ejemplo
INSERT INTO gps_data (latitud, longitud, velocidad, nivel_senal, device_id)
VALUES 
    (4.6097100, -74.0817500, 45.5, 85, 'DEVICE_001'),
    (4.6517100, -74.0737500, 60.2, 92, 'DEVICE_001'),
    (4.6687100, -74.0597500, 35.8, 78, 'DEVICE_002');

-- Mostrar información
SELECT '✅ Base de datos PostgreSQL creada exitosamente' AS mensaje;
SELECT * FROM fn_estadisticas_gps();
