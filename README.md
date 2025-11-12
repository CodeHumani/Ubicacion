# 📍 Sistema de Rastreo GPS

Sistema completo de rastreo GPS con aplicación móvil Flutter y backend NestJS con soporte multi-base de datos (PostgreSQL y SQL Server).

## 🎯 Características del Sistema

### Aplicación Móvil (Flutter)
- ✅ Captura GPS real del dispositivo
- ✅ Captura de velocidad en tiempo real
- ✅ Nivel de señal GPS
- ✅ Fecha y hora automática
- ✅ Rastreo continuo y automático
- ✅ Envío de datos al servidor
- ✅ Interfaz moderna y responsive

### Backend (NestJS)
- ✅ API REST completa
- ✅ Soporte para PostgreSQL y SQL Server
- ✅ Cambio de base de datos con solo modificar `.env`
- ✅ Validación de datos
- ✅ Estadísticas y reportes
- ✅ CORS habilitado

### Base de Datos
- ✅ Scripts SQL listos para PostgreSQL
- ✅ Scripts SQL listos para SQL Server
- ✅ Creación automática de BD desde Node.js
- ✅ Índices optimizados
- ✅ Vistas y procedimientos almacenados

## 📁 Estructura del Proyecto

```
soporte/
├── backend/                    # Backend NestJS
│   ├── src/
│   │   ├── config/            # Configuración de BD
│   │   ├── gps-data/          # Módulo de datos GPS
│   │   └── main.ts
│   ├── scripts/               # Scripts de BD
│   ├── package.json
│   └── env.template
│
├── mobile-app-flutter/        # App móvil Flutter
│   ├── lib/
│   │   ├── models/
│   │   ├── services/
│   │   ├── providers/
│   │   └── screens/
│   ├── android/
│   └── pubspec.yaml
│
└── database/                  # Scripts SQL
    ├── postgres-schema.sql
    └── sqlserver-schema.sql
```

## 🚀 Instalación Rápida

### 1. Clonar o tener el proyecto

### 2. Configurar Backend

```bash
cd backend

# Instalar dependencias
npm install

# Copiar y configurar variables de entorno
copy env.template .env

# Editar .env y cambiar:
# - DB_TYPE (postgresql o sqlserver)
# - Credenciales de tu base de datos
```

### 3. Crear Base de Datos

#### Opción A: Usando Scripts Node.js

```bash
# Para PostgreSQL
npm run create-db:postgres

# Para SQL Server
npm run create-db:sqlserver
```

#### Opción B: Usando Scripts SQL

**PostgreSQL:**
```bash
psql -U postgres -f ../database/postgres-schema.sql
```

**SQL Server:**
```bash
sqlcmd -S localhost -U sa -i ../database/sqlserver-schema.sql
```

### 4. Iniciar Backend

```bash
npm run start:dev
```

El servidor estará disponible en: `http://localhost:3000`

### 5. Configurar App Móvil

```bash
cd ../mobile-app-flutter

# Instalar dependencias
flutter pub get

# Editar lib/services/api_service.dart
# Cambiar la URL según tu caso:
# - Emulador Android: http://10.0.2.2:3000
# - Dispositivo físico: http://TU_IP_LOCAL:3000

# Ejecutar app
flutter run
```

## ⚙️ Configuración de Base de Datos

### Archivo `.env`

El archivo `.env` controla qué base de datos usar. Solo necesitas cambiar `DB_TYPE`:

```env
# Cambiar entre 'postgresql' o 'sqlserver'
DB_TYPE=postgresql

# Configuración PostgreSQL
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DATABASE=gps_tracker_db

# Configuración SQL Server
SQLSERVER_HOST=localhost
SQLSERVER_PORT=1433
SQLSERVER_USER=sa
SQLSERVER_PASSWORD=YourStrong@Password
SQLSERVER_DATABASE=gps_tracker_db
```

### Cambiar de PostgreSQL a SQL Server

1. Detener el backend
2. Crear la BD en SQL Server: `npm run create-db:sqlserver`
3. Cambiar `DB_TYPE=sqlserver` en `.env`
4. Reiniciar el backend: `npm run start:dev`

¡Listo! El sistema ahora usa SQL Server sin cambiar código.

### Cambiar de SQL Server a PostgreSQL

1. Detener el backend
2. Crear la BD en PostgreSQL: `npm run create-db:postgres`
3. Cambiar `DB_TYPE=postgresql` en `.env`
4. Reiniciar el backend: `npm run start:dev`

## 📡 Endpoints de la API

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `POST` | `/gps-data` | Enviar datos GPS |
| `GET` | `/gps-data` | Obtener todos los registros |
| `GET` | `/gps-data/:id` | Obtener un registro |
| `GET` | `/gps-data/statistics` | Obtener estadísticas |
| `GET` | `/gps-data/device/:deviceId` | Registros por dispositivo |

### Ejemplo de Envío de Datos

```bash
curl -X POST http://localhost:3000/gps-data \
  -H "Content-Type: application/json" \
  -d '{
    "latitud": 4.6097100,
    "longitud": -74.0817500,
    "velocidad": 45.5,
    "nivelSenal": 85,
    "deviceId": "DEVICE_001"
  }'
```

### Respuesta

```json
{
  "success": true,
  "message": "Datos GPS registrados exitosamente",
  "data": {
    "id": 1,
    "latitud": 4.60971,
    "longitud": -74.08175,
    "velocidad": 45.5,
    "nivelSenal": 85,
    "fecha": "2025-11-12T10:30:00.000Z",
    "hora": "10:30:00",
    "deviceId": "DEVICE_001"
  }
}
```

## 📱 Uso de la App Móvil

### Primera Vez
1. Abrir la aplicación
2. Conceder permisos de ubicación
3. Ver datos GPS en tiempo real

### Rastreo Manual
1. Presionar "Actualizar Ubicación"
2. Presionar "Enviar Datos Actuales"

### Rastreo Automático
1. Presionar "Iniciar Rastreo Continuo"
2. Los datos se envían automáticamente cada 5-10 segundos
3. Presionar "Detener Rastreo" para parar

## 🗄️ Esquema de Base de Datos

### Tabla: gps_data

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | INT/SERIAL | ID único (auto-incremento) |
| latitud | DECIMAL(10,8) | Latitud (-90 a 90) |
| longitud | DECIMAL(11,8) | Longitud (-180 a 180) |
| velocidad | DECIMAL(5,2) | Velocidad en km/h |
| nivelSenal | INT | Nivel de señal GPS (0-100) |
| fecha | TIMESTAMP | Fecha y hora de captura |
| hora | TIME | Hora de captura |
| fechaRegistro | TIMESTAMP | Fecha de inserción en BD |
| deviceId | VARCHAR(100) | ID del dispositivo |

## 🔧 Requisitos del Sistema

### Backend
- Node.js 18+
- npm 9+
- PostgreSQL 14+ **O** SQL Server 2019+

### App Móvil
- Flutter 3.0+
- Dart 3.0+
- Android SDK (para Android)

## 🐛 Solución de Problemas

### Backend no conecta a la BD

**PostgreSQL:**
```bash
# Verificar que PostgreSQL esté corriendo
# Windows
pg_ctl status

# Verificar conexión
psql -U postgres -d gps_tracker_db
```

**SQL Server:**
```bash
# Verificar servicio
services.msc  # Buscar SQL Server

# Verificar conexión
sqlcmd -S localhost -U sa
```

### App móvil no conecta al backend

1. Verificar que el backend esté corriendo
2. En dispositivo físico, usar la IP local de tu PC
3. Ambos deben estar en la misma red WiFi
4. Desactivar firewall temporalmente si es necesario

### Permisos GPS no funcionan

1. Configuración > Aplicaciones > GPS Tracker > Permisos
2. Habilitar "Ubicación" con acceso "Todo el tiempo"
3. En emulador, configurar ubicación simulada

## 📊 Vistas y Procedimientos

### PostgreSQL

```sql
-- Ver datos recientes
SELECT * FROM v_gps_data_recientes LIMIT 10;

-- Obtener estadísticas
SELECT * FROM fn_estadisticas_gps();
```

### SQL Server

```sql
-- Ver datos recientes
SELECT TOP 10 * FROM v_gps_data_recientes;

-- Obtener estadísticas
EXEC sp_estadisticas_gps;
```

## 🎨 Tecnologías Utilizadas

### Backend
- NestJS 10
- TypeORM
- PostgreSQL (pg)
- SQL Server (mssql)
- Class Validator

### Mobile
- Flutter 3.x
- Geolocator (GPS)
- Provider (Estado)
- HTTP (API calls)
- Permission Handler

## 📄 Licencia

Este proyecto es de código abierto.

## 👨‍💻 Autor

Sistema de Rastreo GPS - 2025

