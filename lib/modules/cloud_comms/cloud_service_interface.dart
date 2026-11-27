// lib/modules/cloud_comms/cloud_service_interface.dart
// MÓDULO 2: Comunicaciones Cloud y Broker MQTT
// Responsable: Emerson Danny Mendoza Hilasaca
// Restricción SSD: Solo gestiona entrada/salida de red y parseo contra JSON Schemas.

import '../../core/contracts/telemetry_dto.dart';
import '../../core/contracts/alert_dto.dart';
import '../../core/contracts/command_dto.dart';
import '../../core/orchestrator/app_orchestrator.dart';

abstract class ICloudCommsService {
  /// Conecta con el broker MQTT (HiveMQ / Mosquitto)
  Future<bool> connect({required String broker, required int port, String? clientToken});

  /// Desconecta limpiamente del broker
  Future<void> disconnect();

  /// Publica telemetría periódica en el tópico smartcare/v1/{id}/telemetry
  Future<void> publishTelemetry(TelemetryDTO telemetry);

  /// Publica una alerta crítica inmediata en smartcare/v1/{id}/alerts
  Future<void> publishAlert(AlertDTO alert);

  /// Envía un comando remoto en smartcare/v1/{id}/commands
  Future<void> sendCommand(CommandDTO command);
}

/// Implementación Mock para desarrollo offline y pruebas unitarias
class MockCloudCommsService implements ICloudCommsService {
  final AppOrchestrator _orchestrator = AppOrchestrator();
  bool _connected = false;

  @override
  Future<bool> connect({required String broker, required int port, String? clientToken}) async {
    _connected = true;
    _orchestrator.updateConnectionStatus(
      isConnected: true,
      brokerHost: broker,
    );
    return true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    _orchestrator.updateConnectionStatus(
      isConnected: false,
      brokerHost: 'none',
    );
  }

  @override
  Future<void> publishTelemetry(TelemetryDTO telemetry) async {
    // En el mock, reenvía directamente al orquestador local
    _orchestrator.dispatchTelemetry(telemetry);
  }

  @override
  Future<void> publishAlert(AlertDTO alert) async {
    _orchestrator.dispatchAlert(alert);
  }

  @override
  Future<void> sendCommand(CommandDTO command) async {
    _orchestrator.requestCommand(command);
  }
}
