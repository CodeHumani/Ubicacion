import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class GpsService {
  // Verificar si los servicios de ubicación están habilitados
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Solicitar permisos de ubicación
  Future<bool> requestLocationPermission() async {
    if (Platform.isAndroid) {
      PermissionStatus permission = await Permission.location.request();
      if (permission.isGranted) {
        await Permission.locationAlways.request();
        return true;
      }
      return permission.isGranted;
    } else if (Platform.isIOS) {
      PermissionStatus permission = await Permission.location.request();
      return permission.isGranted;
    }
    return false;
  }

  // Verificar permisos
  Future<bool> hasLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  // Obtener posición actual
  Future<Position?> getCurrentPosition() async {
    try {
      bool hasPermission = await hasLocationPermission();
      if (!hasPermission) {
        bool granted = await requestLocationPermission();
        if (!granted) return null;
      }
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      return position;
    } catch (e) {
      print('Error obteniendo posición: $e');
      return null;
    }
  }

  // Stream de posiciones (para rastreo continuo)
  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
      timeLimit: Duration(seconds: 5),
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  // Calcular nivel de señal GPS (basado en precisión)
  int calculateSignalStrength(double accuracy) {
    if (accuracy <= 5) return 100; // Excelente
    if (accuracy <= 10) return 90; // Muy buena
    if (accuracy <= 20) return 80; // Buena
    if (accuracy <= 30) return 70; // Regular
    if (accuracy <= 50) return 60; // Baja
    return 50; // Muy baja
  }

  // Abrir configuración de ubicación
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  // Obtener última posición conocida
  Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      print('Error obteniendo última posición: $e');
      return null;
    }
  }
}