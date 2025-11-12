import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/gps_data_model.dart';
import '../services/gps_service.dart';
import '../services/api_service.dart';
import '../services/device_service.dart';

class GpsProvider with ChangeNotifier {
  final GpsService _gpsService = GpsService();
  final ApiService _apiService = ApiService();

  Position? _currentPosition;
  bool _isTracking = false;
  bool _hasPermission = false;
  String _deviceId = '';
  String _statusMessage = 'Esperando...';
  int _recordsSent = 0;
  StreamSubscription<Position>? _positionStreamSubscription;

  // Getters
  Position? get currentPosition => _currentPosition;
  bool get isTracking => _isTracking;
  bool get hasPermission => _hasPermission;
  String get deviceId => _deviceId;
  String get statusMessage => _statusMessage;
  int get recordsSent => _recordsSent;

  double get latitude => _currentPosition?.latitude ?? 0.0;
  double get longitude => _currentPosition?.longitude ?? 0.0;
  double get speed => (_currentPosition?.speed ?? 0.0) * 3.6; // m/s a km/h
  int get signalStrength => _currentPosition != null
      ? _gpsService.calculateSignalStrength(_currentPosition!.accuracy)
      : 0;

  GpsProvider() {
    _initialize();
  }

  // Inicializar
  Future<void> _initialize() async {
    _deviceId = await DeviceService.getDeviceId();
    await checkPermissions();
    notifyListeners();
  }

  // Verificar permisos
  Future<bool> checkPermissions() async {
    _hasPermission = await _gpsService.hasLocationPermission();
    
    if (!_hasPermission) {
      _statusMessage = 'Permisos de ubicación requeridos';
    } else {
      _statusMessage = 'Permisos concedidos';
      await getCurrentLocation();
    }
    
    notifyListeners();
    return _hasPermission;
  }

  // Solicitar permisos
  Future<bool> requestPermissions() async {
    _statusMessage = 'Solicitando permisos...';
    notifyListeners();

    _hasPermission = await _gpsService.requestLocationPermission();
    
    if (_hasPermission) {
      _statusMessage = 'Permisos concedidos';
      await getCurrentLocation();
    } else {
      _statusMessage = 'Permisos denegados';
    }
    
    notifyListeners();
    return _hasPermission;
  }

  // Obtener ubicación actual
  Future<void> getCurrentLocation() async {
    try {
      _statusMessage = 'Obteniendo ubicación...';
      notifyListeners();

      Position? position = await _gpsService.getCurrentPosition();
      
      if (position != null) {
        _currentPosition = position;
        _statusMessage = 'Ubicación obtenida';
      } else {
        _statusMessage = 'No se pudo obtener la ubicación';
      }
    } catch (e) {
      _statusMessage = 'Error: $e';
    }
    
    notifyListeners();
  }

  // Enviar datos al servidor
  Future<bool> sendCurrentData() async {
    if (_currentPosition == null) {
      _statusMessage = 'No hay datos de ubicación';
      notifyListeners();
      return false;
    }

    try {
      GpsDataModel data = GpsDataModel(
        latitud: _currentPosition!.latitude,
        longitud: _currentPosition!.longitude,
        velocidad: (_currentPosition!.speed * 3.6), // m/s a km/h
        nivelSenal: signalStrength,
        deviceId: _deviceId,
      );

      _statusMessage = 'Enviando datos...';
      notifyListeners();

      final result = await _apiService.sendGpsData(data);

      if (result['success']) {
        _recordsSent++;
        _statusMessage = 'Datos enviados ($_recordsSent registros)';
        notifyListeners();
        return true;
      } else {
        _statusMessage = 'Error: ${result['error']}';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _statusMessage = 'Error al enviar: $e';
      notifyListeners();
      return false;
    }
  }

  // Iniciar rastreo continuo
  void startTracking({int intervalSeconds = 5}) {
    if (_isTracking) return;

    _isTracking = true;
    _statusMessage = 'Rastreando...';
    notifyListeners();

    _positionStreamSubscription = _gpsService.getPositionStream().listen(
      (Position position) {
        _currentPosition = position;
        sendCurrentData();
      },
      onError: (error) {
        _statusMessage = 'Error en rastreo: $error';
        notifyListeners();
      },
    );
  }

  // Detener rastreo
  void stopTracking() {
    _isTracking = false;
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _statusMessage = 'Rastreo detenido';
    notifyListeners();
  }

  // Abrir configuración
  Future<void> openSettings() async {
    await _gpsService.openLocationSettings();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }
}
