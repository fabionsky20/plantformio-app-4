import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'plant_type.dart';

/// Health status levels
enum HealthStatus {
  excellent,
  good,
  warning,
  critical,
  unknown,
}

/// Represents the health evaluation of a plant
class PlantHealth {
  final HealthStatus status;
  final List<String> issues;
  final String statusEmoji;
  final String primaryMessage;

  PlantHealth({
    required this.status,
    required this.issues,
    required this.statusEmoji,
    required this.primaryMessage,
  });

  bool get hasIssues => issues.isNotEmpty;

  factory PlantHealth.excellent() {
    return PlantHealth(
      status: HealthStatus.excellent,
      issues: [],
      statusEmoji: '🌟',
      primaryMessage: 'Tutto perfetto!',
    );
  }

  factory PlantHealth.good({List<String> issues = const []}) {
    return PlantHealth(
      status: HealthStatus.good,
      issues: issues,
      statusEmoji: '👍',
      primaryMessage: issues.isNotEmpty ? issues.first : 'Buone condizioni',
    );
  }

  factory PlantHealth.warning({required List<String> issues}) {
    return PlantHealth(
      status: HealthStatus.warning,
      issues: issues,
      statusEmoji: '⚠️',
      primaryMessage: issues.isNotEmpty ? issues.first : 'Attenzione richiesta',
    );
  }

  factory PlantHealth.critical({required List<String> issues}) {
    return PlantHealth(
      status: HealthStatus.critical,
      issues: issues,
      statusEmoji: '🚨',
      primaryMessage: issues.isNotEmpty ? issues.first : 'Intervento urgente',
    );
  }

  factory PlantHealth.unknown() {
    return PlantHealth(
      status: HealthStatus.unknown,
      issues: [],
      statusEmoji: '❓',
      primaryMessage: 'Dati non disponibili',
    );
  }
}

/// Represents a telemetry reading from a device
class Telemetry extends Equatable {
  final String? id;
  final String deviceId;
  final DateTime timestamp;
  final double temperature;
  final double humidity;
  final double moisture;
  final bool lightDetected;
  final String deviceStatus;

  const Telemetry({
    this.id,
    required this.deviceId,
    required this.timestamp,
    required this.temperature,
    required this.humidity,
    required this.moisture,
    required this.lightDetected,
    this.deviceStatus = 'ok',
  });

  /// Format temperature with unit
  String get temperatureFormatted => '${temperature.toStringAsFixed(1)}°C';

  /// Format humidity with unit
  String get humidityFormatted => '${humidity.toStringAsFixed(0)}%';

  /// Format moisture with unit
  String get moistureFormatted => '${moisture.toStringAsFixed(0)}%';

  /// Light status as text
  String get lightStatusText => lightDetected ? 'Luce rilevata' : 'Buio';

  /// Formatted time
  String get formattedTime => DateFormat('HH:mm').format(timestamp);

  /// Formatted date
  String get formattedDate => DateFormat('dd/MM/yyyy').format(timestamp);

  /// Formatted date and time
  String get formattedDateTime => DateFormat('dd/MM HH:mm').format(timestamp);

  /// Evaluate plant health based on thresholds
  PlantHealth evaluateHealth(PlantThresholds thresholds) {
    final List<String> issues = [];
    int criticalCount = 0;
    int warningCount = 0;

    // Check temperature
    if (temperature < thresholds.tempMin - 5 || temperature > thresholds.tempMax + 5) {
      issues.add(temperature < thresholds.tempMin
          ? 'Temperatura troppo bassa (${temperature.toStringAsFixed(1)}°C)'
          : 'Temperatura troppo alta (${temperature.toStringAsFixed(1)}°C)');
      criticalCount++;
    } else if (temperature < thresholds.tempMin || temperature > thresholds.tempMax) {
      issues.add(temperature < thresholds.tempMin
          ? 'Temperatura bassa (${temperature.toStringAsFixed(1)}°C)'
          : 'Temperatura alta (${temperature.toStringAsFixed(1)}°C)');
      warningCount++;
    }

    // Check humidity
    if (humidity < thresholds.humidityMin - 15 || humidity > thresholds.humidityMax + 15) {
      issues.add(humidity < thresholds.humidityMin
          ? 'Umidità aria molto bassa (${humidity.toStringAsFixed(0)}%)'
          : 'Umidità aria molto alta (${humidity.toStringAsFixed(0)}%)');
      criticalCount++;
    } else if (humidity < thresholds.humidityMin || humidity > thresholds.humidityMax) {
      issues.add(humidity < thresholds.humidityMin
          ? 'Umidità aria bassa (${humidity.toStringAsFixed(0)}%)'
          : 'Umidità aria alta (${humidity.toStringAsFixed(0)}%)');
      warningCount++;
    }

    // Check soil moisture
    if (moisture < thresholds.moistureMin - 15) {
      issues.add('Terreno molto secco! Innaffiare subito (${moisture.toStringAsFixed(0)}%)');
      criticalCount++;
    } else if (moisture > thresholds.moistureMax + 15) {
      issues.add('Terreno troppo bagnato! Rischio marciume (${moisture.toStringAsFixed(0)}%)');
      criticalCount++;
    } else if (moisture < thresholds.moistureMin) {
      issues.add('Terreno secco, innaffiare presto (${moisture.toStringAsFixed(0)}%)');
      warningCount++;
    } else if (moisture > thresholds.moistureMax) {
      issues.add('Terreno molto umido (${moisture.toStringAsFixed(0)}%)');
      warningCount++;
    }

    // Determine overall status
    if (criticalCount > 0) {
      return PlantHealth.critical(issues: issues);
    } else if (warningCount > 0) {
      return PlantHealth.warning(issues: issues);
    } else if (issues.isEmpty) {
      return PlantHealth.excellent();
    } else {
      return PlantHealth.good(issues: issues);
    }
  }

  @override
  List<Object?> get props => [
    id,
    deviceId,
    timestamp,
    temperature,
    humidity,
    moisture,
    lightDetected,
    deviceStatus,
  ];
}