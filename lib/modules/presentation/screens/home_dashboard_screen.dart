// lib/modules/presentation/screens/home_dashboard_screen.dart
// MÓDULO 3: Presentación, Mapas y Alertas UI/UX
// Responsable: Marco Ponce de León Aguilar
// Restricción SSD: Solo consume estados del Orquestador mediante Streams y emite comandos.

import 'package:flutter/material.dart';
import '../../../core/orchestrator/app_orchestrator.dart';
import '../../../core/contracts/telemetry_dto.dart';
import '../../../core/contracts/alert_dto.dart';
import '../../../core/contracts/command_dto.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final AppOrchestrator _orchestrator = AppOrchestrator();

  @override
  void initState() {
    super.initState();
    // Escucha alertas críticas para desplegar diálogo prioritario
    _orchestrator.alertsStream.listen((alert) {
      if (mounted) {
        _showEmergencyDialog(alert);
      }
    });
  }

  void _onLocateNowPressed() {
    final command = CommandDTO(
      commandId: 'cmd-${DateTime.now().millisecondsSinceEpoch}',
      targetDeviceId: 'dev-unsa-001',
      commandType: 'REQUEST_LOCATION_NOW',
      timestamp: DateTime.now(),
      issuer: 'guardian-marco',
    );
    _orchestrator.requestCommand(command);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Solicitud "Localizar Ahora" despachada por el Orquestador...'),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  void _showEmergencyDialog(AlertDTO alert) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.red.shade50,
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('¡ALERTA DE EMERGENCIA!', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Tipo de alerta: ${alert.alertType}\n'
          'Ubicación: (${alert.location.latitude}, ${alert.location.longitude})\n'
          'Detalle: ${alert.metadata['description'] ?? "Sin descripción"}',
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido / Atender Auxilio', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartCare & GeoTracker 🛰️'),
        backgroundColor: const Color(0xFF1A365D),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<TelemetryDTO>(
        stream: _orchestrator.telemetryStream,
        initialData: _orchestrator.lastTelemetry,
        builder: (context, snapshot) {
          final telemetry = snapshot.data;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tarjeta de Estado
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Estado del Usuario Vulnerable:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Dispositivo: ${telemetry?.deviceId ?? "Desconectado"}'),
                        Text('Batería: ${telemetry?.batteryLevel ?? 0}%'),
                        Text('Latitud: ${telemetry?.coordinates.latitude.toStringAsFixed(6) ?? "--"}'),
                        Text('Longitud: ${telemetry?.coordinates.longitude.toStringAsFixed(6) ?? "--"}'),
                        Text('Fuerza G: ${telemetry?.motion.magnitudeG.toStringAsFixed(2) ?? "--"} g'),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Botón Localizar Ahora
                ElevatedButton.icon(
                  onPressed: _onLocateNowPressed,
                  icon: const Icon(Icons.my_location),
                  label: const Text('LOCALIZAR AHORA (GPS BAJO DEMANDA)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2B6CB0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
