// lib/core/contracts/alert_dto.dart
// Contrato Inmutable de Alertas Críticas (SSD Contract)

class AlertDTO {
  final String alertId;
  final String deviceId;
  final String alertType;
  final String severity;
  final DateTime timestamp;
  final AlertLocationDTO location;
  final Map<String, dynamic> metadata;

  const AlertDTO({
    required this.alertId,
    required this.deviceId,
    required this.alertType,
    required this.severity,
    required this.timestamp,
    required this.location,
    required this.metadata,
  });

  Map<String, dynamic> toJson() => {
        'alert_id': alertId,
        'device_id': deviceId,
        'alert_type': alertType,
        'severity': severity,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'location': location.toJson(),
        'metadata': metadata,
      };

  factory AlertDTO.fromJson(Map<String, dynamic> json) => AlertDTO(
        alertId: json['alert_id'] as String,
        deviceId: json['device_id'] as String,
        alertType: json['alert_type'] as String,
        severity: json['severity'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        location: AlertLocationDTO.fromJson(
            json['location'] as Map<String, dynamic>),
        metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
      );
}

class AlertLocationDTO {
  final double latitude;
  final double longitude;

  const AlertLocationDTO({
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };

  factory AlertLocationDTO.fromJson(Map<String, dynamic> json) =>
      AlertLocationDTO(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
      );
}
