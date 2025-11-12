import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/gps_provider.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      final provider = Provider.of<GpsProvider>(context, listen: false);
      if (!provider.isTracking && provider.hasPermission) {
        provider.getCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Tracker'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Consumer<GpsProvider>(
        builder: (context, gpsProvider, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer,
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDeviceCard(gpsProvider),
                    const SizedBox(height: 16),

                    _buildGpsDataGrid(gpsProvider),
                    const SizedBox(height: 16),

                    _buildStatusCard(gpsProvider),
                    const SizedBox(height: 16),

                    _buildControlButtons(context, gpsProvider),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceCard(GpsProvider provider) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              Icons.smartphone,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'ID del Dispositivo',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              provider.deviceId,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGpsDataGrid(GpsProvider provider) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildDataCard(
          icon: Icons.location_on,
          title: 'Latitud',
          value: provider.latitude.toStringAsFixed(6),
          color: Colors.blue,
        ),
        _buildDataCard(
          icon: Icons.location_on,
          title: 'Longitud',
          value: provider.longitude.toStringAsFixed(6),
          color: Colors.green,
        ),
        _buildDataCard(
          icon: Icons.speed,
          title: 'Velocidad',
          value: '${provider.speed.toStringAsFixed(1)} km/h',
          color: Colors.orange,
        ),
        _buildDataCard(
          icon: Icons.signal_cellular_alt,
          title: 'Señal GPS',
          value: '${provider.signalStrength}%',
          color: _getSignalColor(provider.signalStrength),
        ),
      ],
    );
  }

  Widget _buildDataCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(GpsProvider provider) {
    return Card(
      elevation: 4,
      color: provider.isTracking
          ? Colors.green.shade50
          : Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  provider.isTracking
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: provider.isTracking ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  provider.isTracking ? 'RASTREANDO' : 'INACTIVO',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: provider.isTracking ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              provider.statusMessage,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (provider.recordsSent > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '📤 ${provider.recordsSent} registros enviados',
                  style: TextStyle(
                    color: Colors.blue.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildControlButtons(BuildContext context, GpsProvider provider) {
    if (!provider.hasPermission) {
      return ElevatedButton.icon(
        onPressed: () async {
          await provider.requestPermissions();
        },
        icon: const Icon(Icons.location_on),
        label: const Text('Solicitar Permisos de Ubicación'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
      );
    }

    return Column(
      children: [
        if (!provider.isTracking) ...[
          ElevatedButton.icon(
            onPressed: () async {
              await provider.getCurrentLocation();
            },
            icon: const Icon(Icons.my_location),
            label: const Text('Actualizar Ubicación'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: provider.currentPosition != null
                ? () async {
                    await provider.sendCurrentData();
                  }
                : null,
            icon: const Icon(Icons.send),
            label: const Text('Enviar Datos Actuales'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              provider.startTracking();
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Rastreo Continuo'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ] else ...[
          ElevatedButton.icon(
            onPressed: () {
              provider.stopTracking();
            },
            icon: const Icon(Icons.stop),
            label: const Text('Detener Rastreo'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ],
    );
  }

  Color _getSignalColor(int signal) {
    if (signal >= 80) return Colors.green;
    if (signal >= 60) return Colors.orange;
    return Colors.red;
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GPS Tracker Mobile App', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Esta aplicación captura:'),
            Text('• Ubicación GPS (latitud/longitud)'),
            Text('• Velocidad de desplazamiento'),
            Text('• Nivel de señal GPS'),
            Text('• Fecha y hora'),
            SizedBox(height: 8),
            Text('Los datos se envían a un servidor backend que los almacena en una base de datos.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
