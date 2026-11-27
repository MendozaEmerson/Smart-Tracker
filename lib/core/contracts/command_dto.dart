// lib/core/contracts/command_dto.dart
// Contrato Inmutable de Comandos Remotos (SSD Contract)

class CommandDTO {
  final String commandId;
  final String targetDeviceId;
  final String commandType;
  final DateTime timestamp;
  final String issuer;
  final Map<String, dynamic> parameters;

  const CommandDTO({
    required this.commandId,
    required this.targetDeviceId,
    required this.commandType,
    required this.timestamp,
    required this.issuer,
    this.parameters = const {},
  });

  Map<String, dynamic> toJson() => {
        'command_id': commandId,
        'target_device_id': targetDeviceId,
        'command_type': commandType,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'issuer': issuer,
        'parameters': parameters,
      };

  factory CommandDTO.fromJson(Map<String, dynamic> json) => CommandDTO(
        commandId: json['command_id'] as String,
        targetDeviceId: json['target_device_id'] as String,
        commandType: json['command_type'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        issuer: json['issuer'] as String,
        parameters: (json['parameters'] as Map<String, dynamic>?) ?? {},
      );
}
