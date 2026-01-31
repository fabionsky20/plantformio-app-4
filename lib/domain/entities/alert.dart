import 'package:equatable/equatable.dart';

/// Represents an alert notification
class Alert extends Equatable {
  /// Unique identifier
  final String id;
  
  /// Device that triggered the alert
  final String deviceId;
  
  /// Device name for display
  final String? deviceName;
  
  /// Installation ID
  final String installationId;
  
  /// Alert type identifier
  final AlertType type;
  
  /// Severity level
  final AlertSeverity severity;
  
  /// Human-readable message
  final String message;
  
  /// Value that triggered the alert
  final double? value;
  
  /// Threshold that was exceeded
  final double? threshold;
  
  /// Whether the alert has been acknowledged
  final bool acknowledged;
  
  /// When the alert was created
  final DateTime createdAt;
  
  /// When the alert was acknowledged
  final DateTime? acknowledgedAt;

  const Alert({
    required this.id,
    required this.deviceId,
    this.deviceName,
    required this.installationId,
    required this.type,
    required this.severity,
    required this.message,
    this.value,
    this.threshold,
    required this.acknowledged,
    required this.createdAt,
    this.acknowledgedAt,
  });

  /// Creates a copy with optional new values
  Alert copyWith({
    String? id,
    String? deviceId,
    String? deviceName,
    String? installationId,
    AlertType? type,
    AlertSeverity? severity,
    String? message,
    double? value,
    double? threshold,
    bool? acknowledged,
    DateTime? createdAt,
    DateTime? acknowledgedAt,
  }) {
    return Alert(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      installationId: installationId ?? this.installationId,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      message: message ?? this.message,
      value: value ?? this.value,
      threshold: threshold ?? this.threshold,
      acknowledged: acknowledged ?? this.acknowledged,
      createdAt: createdAt ?? this.createdAt,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
    );
  }

  /// Emoji for alert type
  String get emoji {
    switch (type) {
      case AlertType.tempLow:
      case AlertType.tempCriticalLow:
        return '🥶';
      case AlertType.tempHigh:
      case AlertType.tempCriticalHigh:
        return '🥵';
      case AlertType.moistureLow:
      case AlertType.moistureCritical:
        return '💧';
      case AlertType.humidityLow:
      case AlertType.humidityHigh:
        return '💨';
      case AlertType.deviceOffline:
        return '📡';
      case AlertType.deviceOnline:
        return '✅';
    }
  }

  /// Icon name for the alert
  String get iconName {
    switch (type) {
      case AlertType.tempLow:
      case AlertType.tempCriticalLow:
        return 'thermometer_low';
      case AlertType.tempHigh:
      case AlertType.tempCriticalHigh:
        return 'thermometer_high';
      case AlertType.moistureLow:
      case AlertType.moistureCritical:
        return 'water_drop';
      case AlertType.humidityLow:
      case AlertType.humidityHigh:
        return 'humidity';
      case AlertType.deviceOffline:
        return 'wifi_off';
      case AlertType.deviceOnline:
        return 'wifi';
    }
  }

  /// Formatted time string
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    
    if (diff.inMinutes < 1) return 'Adesso';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min fa';
    if (diff.inHours < 24) return '${diff.inHours} ore fa';
    if (diff.inDays < 7) return '${diff.inDays} giorni fa';
    
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  @override
  List<Object?> get props => [
    id,
    deviceId,
    deviceName,
    installationId,
    type,
    severity,
    message,
    value,
    threshold,
    acknowledged,
    createdAt,
    acknowledgedAt,
  ];
}

/// Alert type identifiers
enum AlertType {
  tempLow('temp_low'),
  tempHigh('temp_high'),
  tempCriticalLow('temp_critical_low'),
  tempCriticalHigh('temp_critical_high'),
  moistureLow('moisture_low'),
  moistureCritical('moisture_critical'),
  humidityLow('humidity_low'),
  humidityHigh('humidity_high'),
  deviceOffline('device_offline'),
  deviceOnline('device_online');

  final String value;
  const AlertType(this.value);

  static AlertType fromString(String value) {
    return AlertType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AlertType.deviceOffline,
    );
  }
}

/// Alert severity levels
enum AlertSeverity {
  warning('warning'),
  critical('critical'),
  info('info');

  final String value;
  const AlertSeverity(this.value);

  static AlertSeverity fromString(String value) {
    return AlertSeverity.values.firstWhere(
      (severity) => severity.value == value,
      orElse: () => AlertSeverity.warning,
    );
  }
}
