# GPS Tracker Mobile - Flutter

Aplicación móvil Flutter para captura y envío de datos GPS en tiempo real.

## 🚀 Características

- ✅ Captura de ubicación GPS real del dispositivo
- ✅ Captura de velocidad en tiempo real
- ✅ Cálculo del nivel de señal GPS
- ✅ Envío automático de datos al servidor backend
- ✅ Rastreo continuo en tiempo real
- ✅ Interfaz moderna y amigable
- ✅ Soporte para Android (e iOS)

## 📋 Requisitos Previos

- Flutter SDK 3.0 o superior
- Dart 3.0 o superior
- Android Studio / VS Code
- Dispositivo Android o emulador (con GPS habilitado)

## 🔧 Instalación

### 1. Instalar dependencias

```bash
cd mobile-app-flutter
flutter pub get
```

### 2. Configurar la URL del servidor

Edita el archivo `lib/services/api_service.dart` y cambia la URL base:

```dart
// Para emulador Android
static const String baseUrl = 'http://10.0.2.2:3000';

// Para dispositivo físico (usa la IP de tu PC en la red local)
static const String baseUrl = 'http://192.168.1.XXX:3000';
```

### 3. Permisos (Ya configurados)

Los permisos de ubicación ya están configurados en:
- `android/app/src/main/AndroidManifest.xml`

## 🎯 Ejecutar la Aplicación

### Modo Debug (desarrollo)

```bash
flutter run
```

### Construir APK para Android

```bash
# APK de debug
flutter build apk --debug

# APK de release
flutter build apk --release

# El APK se generará en: build/app/outputs/flutter-apk/
```

### Instalar en dispositivo físico

```bash
# Conecta tu dispositivo Android por USB y habilita depuración USB
flutter install
```

## 📱 Uso de la Aplicación

### Primera vez
1. Abre la aplicación
2. Concede los permisos de ubicación cuando se soliciten
3. Presiona "Actualizar Ubicación" para obtener tu posición actual

### Enviar datos manualmente
1. Presiona "Actualizar Ubicación"
2. Presiona "Enviar Datos Actuales"

### Rastreo continuo
1. Presiona "Iniciar Rastreo Continuo"
2. La app enviará datos automáticamente al servidor
3. Presiona "Detener Rastreo" cuando quieras parar

## 🔍 Datos que Captura

| Campo | Descripción |
|-------|-------------|
| **Latitud** | Coordenada de latitud en grados decimales |
| **Longitud** | Coordenada de longitud en grados decimales |
| **Velocidad** | Velocidad de desplazamiento en km/h |
| **Nivel de Señal** | Calidad de la señal GPS (0-100%) |
| **Fecha** | Fecha y hora de captura |
| **Device ID** | Identificador único del dispositivo |

## 🛠️ Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada
├── models/
│   └── gps_data_model.dart           # Modelo de datos GPS
├── services/
│   ├── gps_service.dart              # Servicio de GPS
│   ├── api_service.dart              # Comunicación con backend
│   └── device_service.dart           # Info del dispositivo
├── providers/
│   └── gps_provider.dart             # Gestor de estado
└── screens/
    └── home_screen.dart              # Pantalla principal
```

## 🔌 Conexión con el Backend

Asegúrate de que el servidor backend esté corriendo:

```bash
cd ../backend
npm run start:dev
```

El servidor debe estar en: `http://localhost:3000`

## 🐛 Solución de Problemas

### No se obtiene ubicación
- Verifica que el GPS esté habilitado en el dispositivo
- Concede permisos de ubicación a la app
- En emulador, configura una ubicación simulada

### Error de conexión con el servidor
- Verifica que el backend esté corriendo
- Verifica la URL en `api_service.dart`
- En dispositivo físico, usa la IP local de tu PC
- Asegúrate de estar en la misma red WiFi

### Permisos no funcionan
- Ve a Configuración > Aplicaciones > GPS Tracker > Permisos
- Habilita permisos de ubicación "Todo el tiempo" o "Solo mientras se usa"

## 📦 Dependencias Principales

- `geolocator`: Acceso al GPS del dispositivo
- `permission_handler`: Manejo de permisos
- `http`: Peticiones HTTP al backend
- `provider`: Gestión de estado
- `device_info_plus`: Información del dispositivo

## 📄 Licencia

Este proyecto es de código abierto.

