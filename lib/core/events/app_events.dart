// lib/core/events/app_events.dart
// Eventos inmutables del Orquestador (Patrón Event Bus / SSD)

import '../contracts/telemetry_dto.dart';
import '../contracts/alert_dto.dart';
import '../contracts/command_dto.dart';

abstract class AppEvent {
  final DateTime eventTimestamp;
  AppEvent() : eventTimestamp = DateTime.now();
}

/// Emitido cuando el Módulo 1 (Sensores) o Módulo 2 (MQTT) recibe telemetría
class TelemetryUpdatedEvent extends AppEvent {
  final TelemetryDTO telemetry;
  TelemetryUpdatedEvent(this.telemetry);
}

/// Emitido ante una alerta crítica de emergencia (Caída, SOS, Geocerca)
class EmergencyAlertEvent extends AppEvent {
  final AlertDTO alert;
  EmergencyAlertEvent(this.alert);
}

/// Emitido desde el Módulo 3 (UI) cuando el usuario solicita una acción (ej. "Localizar Ahora")
class OutgoingCommandEvent extends AppEvent {
  final CommandDTO command;
  OutgoingCommandEvent(this.command);
}

/// Emitido por el Módulo 2 para notificar el estado de conexión con el Broker Cloud
class CloudConnectionStateEvent extends AppEvent {
  final bool isConnected;
  final String brokerHost;
  final String? errorMessage;

  CloudConnectionStateEvent({
    required this.isConnected,
    required this.brokerHost,
    this.errorMessage,
  });
}
