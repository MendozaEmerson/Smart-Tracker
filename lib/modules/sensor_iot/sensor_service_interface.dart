// lib/modules/sensor_iot/sensor_service_interface.dart
// MÓDULO 1: Adquisición Telemétrica y Cinemática IoT
// Responsable: Claudia Concepción Contreras
// Restricción SSD: Solo produce instancias de TelemetryDTO y AlertDTO.

import '../../core/contracts/telemetry_dto.dart';
import '../../core/contracts/alert_dto.dart';
import '../../core/orchestrator/app_orchestrator.dart';

abstract class ISensorIoTService {
  /// Inicia el muestreo de acelerómetro y GPS
  Future<void> startListening();

  /// Detiene el muestreo para ahorrar batería
  Future<void> stopListening();

  /// Fuerza una lectura instantánea de coordenadas satelitales (GPS Bajo Demanda)
  Future<CoordinatesDTO> getCurrentCoordinates();

  /// Evalúa el algoritmo de umbral de caída: |A| = sqrt(x^2 + y^2 + z^2)
  bool evaluateFallCondition(double x, double y, double z);
}

/// Implementación Mock / Simulador para desarrollo sin hardware físico
class MockSensorIoTService implements ISensorIoTService {
  final AppOrchestrator _orchestrator = AppOrchestrator();
  bool _isListening = false;

  @override
  Future<void> startListening() async {
    _isListening = true;
    // Emite una telemetría base simulada inicial en Arequipa
    _orchestrator.dispatchTelemetry(
      TelemetryDTO(
        deviceId: 'dev-unsa-001',
        timestamp: DateTime.now(),
        coordinates: const CoordinatesDTO(
          latitude: -16.409047,
          longitude: -71.537451,
          accuracy: 4.2,
          altitude: 2325.0,
        ),
        motion: const MotionDTO(
          magnitudeG: 0.98,
          isStatic: false,
          fallDetected: false,
        ),
        batteryLevel: 85,
        status: 'NORMAL',
      ),
    );
  }

  @override
  Future<void> stopListening() async {
    _isListening = false;
  }

  @override
  Future<CoordinatesDTO> getCurrentCoordinates() async {
    return const CoordinatesDTO(
      latitude: -16.409047,
      longitude: -71.537451,
      accuracy: 2.5,
      altitude: 2325.0,
    );
  }

  @override
  bool evaluateFallCondition(double x, double y, double z) {
    // Umbral de impacto severo (> 3.0g)
    final double magnitude = (x * x + y * y + z * z);
    return magnitude > (3.0 * 3.0);
  }

  /// Método de prueba para simular una caída súbita desde pruebas unitarias o UI
  void triggerMockFallAlert() {
    _orchestrator.dispatchAlert(
      AlertDTO(
        alertId: 'mock-alert-${DateTime.now().millisecondsSinceEpoch}',
        deviceId: 'dev-unsa-001',
        alertType: 'FALL_IMPACT',
        severity: 'CRITICAL',
        timestamp: DateTime.now(),
        location: const AlertLocationDTO(
          latitude: -16.409047,
          longitude: -71.537451,
        ),
        metadata: {
          'impact_g': 3.92,
          'inactivity_duration_sec': 5,
          'description': 'Simulación de caída: impacto 3.92g seguido de inmovilidad',
        },
      ),
    );
  }
}
