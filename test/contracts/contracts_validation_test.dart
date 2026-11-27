// test/contracts/contracts_validation_test.dart
// Prueba de Validación de Contratos JSON (SSD)

import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/contracts/telemetry_dto.dart';
import '../../lib/core/contracts/alert_dto.dart';
import '../../lib/core/contracts/command_dto.dart';

void main() {
  group('SSD Contracts Serialization & Deserialization Tests', () {
    test('TelemetryDTO roundtrip serialization conforms to schema', () {
      final now = DateTime.now();
      final original = TelemetryDTO(
        deviceId: 'dev-unsa-001',
        timestamp: now,
        coordinates: const CoordinatesDTO(
          latitude: -16.409047,
          longitude: -71.537451,
          accuracy: 3.5,
          altitude: 2325.0,
          speed: 1.2,
        ),
        motion: const MotionDTO(
          magnitudeG: 1.02,
          isStatic: false,
          fallDetected: false,
        ),
        batteryLevel: 90,
        status: 'NORMAL',
      );

      final jsonMap = original.toJson();
      expect(jsonMap['device_id'], 'dev-unsa-001');
      expect(jsonMap['coordinates']['latitude'], -16.409047);
      expect(jsonMap['motion']['fall_detected'], false);

      final restored = TelemetryDTO.fromJson(jsonMap);
      expect(restored.deviceId, original.deviceId);
      expect(restored.coordinates.latitude, original.coordinates.latitude);
      expect(restored.motion.magnitudeG, original.motion.magnitudeG);
    });

    test('AlertDTO roundtrip serialization conforms to schema', () {
      final now = DateTime.now();
      final alert = AlertDTO(
        alertId: '550e8400-e29b-41d4-a716-446655440000',
        deviceId: 'dev-unsa-001',
        alertType: 'FALL_IMPACT',
        severity: 'CRITICAL',
        timestamp: now,
        location: const AlertLocationDTO(
          latitude: -16.409047,
          longitude: -71.537451,
        ),
        metadata: {'impact_g': 3.85, 'description': 'Impacto severo'},
      );

      final jsonMap = alert.toJson();
      expect(jsonMap['alert_type'], 'FALL_IMPACT');
      expect(jsonMap['severity'], 'CRITICAL');

      final restored = AlertDTO.fromJson(jsonMap);
      expect(restored.alertId, alert.alertId);
      expect(restored.location.longitude, alert.location.longitude);
    });

    test('CommandDTO roundtrip serialization conforms to schema', () {
      final now = DateTime.now();
      final command = CommandDTO(
        commandId: 'cmd-999',
        targetDeviceId: 'dev-unsa-001',
        commandType: 'REQUEST_LOCATION_NOW',
        timestamp: now,
        issuer: 'guardian-emerson',
      );

      final jsonMap = command.toJson();
      expect(jsonMap['command_type'], 'REQUEST_LOCATION_NOW');

      final restored = CommandDTO.fromJson(jsonMap);
      expect(restored.commandId, command.commandId);
      expect(restored.issuer, command.issuer);
    });
  });
}
