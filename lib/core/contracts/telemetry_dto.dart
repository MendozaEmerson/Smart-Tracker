// lib/core/contracts/telemetry_dto.dart
// Contrato Inmutable de Telemetría (SSD Contract)

class TelemetryDTO {
  final String deviceId;
  final DateTime timestamp;
  final CoordinatesDTO coordinates;
  final MotionDTO motion;
  final int batteryLevel;
  final String status;

  const TelemetryDTO({
    required this.deviceId,
    required this.timestamp,
    required this.coordinates,
    required this.motion,
    required this.batteryLevel,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'coordinates': coordinates.toJson(),
        'motion': motion.toJson(),
        'battery_level': batteryLevel,
        'status': status,
      };

  factory TelemetryDTO.fromJson(Map<String, dynamic> json) => TelemetryDTO(
        deviceId: json['device_id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        coordinates: CoordinatesDTO.fromJson(
            json['coordinates'] as Map<String, dynamic>),
        motion: MotionDTO.fromJson(json['motion'] as Map<String, dynamic>),
        batteryLevel: json['battery_level'] as int,
        status: json['status'] as String,
      );
}

class CoordinatesDTO {
  final double latitude;
  final double longitude;
  final double accuracy;
  final double altitude;
  final double speed;

  const CoordinatesDTO({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    this.speed = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'altitude': altitude,
        'speed': speed,
      };

  factory CoordinatesDTO.fromJson(Map<String, dynamic> json) => CoordinatesDTO(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        accuracy: (json['accuracy'] as num).toDouble(),
        altitude: (json['altitude'] as num).toDouble(),
        speed: ((json['speed'] ?? 0.0) as num).toDouble(),
      );
}

class MotionDTO {
  final double magnitudeG;
  final bool isStatic;
  final bool fallDetected;

  const MotionDTO({
    required this.magnitudeG,
    required this.isStatic,
    required this.fallDetected,
  });

  Map<String, dynamic> toJson() => {
        'magnitude_g': magnitudeG,
        'is_static': isStatic,
        'fall_detected': fallDetected,
      };

  factory MotionDTO.fromJson(Map<String, dynamic> json) => MotionDTO(
        magnitudeG: (json['magnitude_g'] as num).toDouble(),
        isStatic: json['is_static'] as bool,
        fallDetected: json['fall_detected'] as bool,
      );
}
