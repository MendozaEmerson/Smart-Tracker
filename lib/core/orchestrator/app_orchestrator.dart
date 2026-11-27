// lib/core/orchestrator/app_orchestrator.dart
// Orquestador Central del Sistema (Mediador y Bus de Eventos SSD)

import 'dart:async';
import '../events/app_events.dart';
import '../contracts/telemetry_dto.dart';
import '../contracts/alert_dto.dart';
import '../contracts/command_dto.dart';

class AppOrchestrator {
  // Patrón Singleton
  static final AppOrchestrator _instance = AppOrchestrator._internal();
  factory AppOrchestrator() => _instance;
  AppOrchestrator._internal();

  // Controladores de flujo reactivos (Streams)
  final _telemetryController = StreamController<TelemetryDTO>.broadcast();
  final _alertsController = StreamController<AlertDTO>.broadcast();
  final _commandsController = StreamController<CommandDTO>.broadcast();
  final _connectionController = StreamController<CloudConnectionStateEvent>.broadcast();

  // Streams públicos de solo lectura para los módulos
  Stream<TelemetryDTO> get telemetryStream => _telemetryController.stream;
  Stream<AlertDTO> get alertsStream => _alertsController.stream;
  Stream<CommandDTO> get commandsStream => _commandsController.stream;
  Stream<CloudConnectionStateEvent> get connectionStream => _connectionController.stream;

  // Estado en memoria del último punto conocido
  TelemetryDTO? _lastTelemetry;
  TelemetryDTO? get lastTelemetry => _lastTelemetry;

  AlertDTO? _lastAlert;
  AlertDTO? get lastAlert => _lastAlert;

  // ----------------- MÉTODOS DE MEDIACIÓN (SSD API) -----------------

  /// Llamado por el Módulo 1 (Sensores) o Módulo 2 (MQTT) al recibir nueva telemetría
  void dispatchTelemetry(TelemetryDTO telemetry) {
    _lastTelemetry = telemetry;
    _telemetryController.add(telemetry);
  }

  /// Llamado por el Módulo 1 (Detección de Caídas) o Módulo 2 (Alerta MQTT entrante)
  void dispatchAlert(AlertDTO alert) {
    _lastAlert = alert;
    _alertsController.add(alert);
  }

  /// Llamado por el Módulo 3 (UI) cuando el usuario solicita una acción (ej. "Localizar Ahora")
  void requestCommand(CommandDTO command) {
    _commandsController.add(command);
  }

  /// Llamado por el Módulo 2 para notificar cambios en el enlace MQTT
  void updateConnectionStatus({
    required bool isConnected,
    required String brokerHost,
    String? errorMessage,
  }) {
    _connectionController.add(CloudConnectionStateEvent(
      isConnected: isConnected,
      brokerHost: brokerHost,
      errorMessage: errorMessage,
    ));
  }

  /// Liberación de recursos
  void dispose() {
    _telemetryController.close();
    _alertsController.close();
    _commandsController.close();
    _connectionController.close();
  }
}
