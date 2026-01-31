import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/entities/device.dart';
import '../../../../domain/entities/telemetry.dart';

/// Card widget displaying a device with its current status
class DeviceCard extends StatelessWidget {
  final Device device;
  final Telemetry? latestTelemetry;
  final VoidCallback? onTap;

  const DeviceCard({
    super.key,
    required this.device,
    this.latestTelemetry,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final health = latestTelemetry != null && device.thresholds != null
        ? _evaluateHealth(latestTelemetry!, device.thresholds!)
        : null;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, health?.status),
              const SizedBox(height: 16),
              if (latestTelemetry != null)
                _buildSensorReadings(context, health)
              else
                _buildNoDataState(context),
              const SizedBox(height: 8),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, HealthStatus? status) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getStatusColor(status).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              device.plantEmoji ?? '🌱',
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                device.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                device.plantTypeName ?? 'Pianta',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
        _buildStatusBadge(context, status),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, HealthStatus? status) {
    final color = _getStatusColor(status);
    final text = _getStatusText(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorReadings(BuildContext context, _PlantHealth? health) {
    return Column(
      children: [
        Row(
          children: [
            _buildSensorReading(
              context,
              icon: Icons.thermostat_outlined,
              label: 'Temp',
              value: '${latestTelemetry!.temperature.toStringAsFixed(1)}°C',
              color: AppTheme.temperatureColor,
            ),
            _buildSensorReading(
              context,
              icon: Icons.water_drop_outlined,
              label: 'Umidità',
              value: '${latestTelemetry!.humidity.toStringAsFixed(0)}%',
              color: AppTheme.humidityColor,
            ),
            _buildSensorReading(
              context,
              icon: Icons.grass_outlined,
              label: 'Terreno',
              value: '${latestTelemetry!.moisture.toStringAsFixed(0)}%',
              color: AppTheme.moistureColor,
            ),
            _buildSensorReading(
              context,
              icon: latestTelemetry!.lightDetected
                  ? Icons.wb_sunny_outlined
                  : Icons.nights_stay_outlined,
              label: 'Luce',
              value: latestTelemetry!.lightDetected ? 'Sì' : 'No',
              color: AppTheme.lightColor,
            ),
          ],
        ),
        if (health != null && health.hasIssues) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(health.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(health.statusEmoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    health.primaryMessage,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getStatusColor(health.status),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSensorReading(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required Color color,
      }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            device.isOnline ? Icons.hourglass_empty : Icons.cloud_off,
            size: 16,
            color: AppTheme.textSecondaryColor,
          ),
          const SizedBox(width: 8),
          Text(
            device.isOnline ? 'In attesa di dati...' : 'Dispositivo offline',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(Icons.access_time, size: 12, color: AppTheme.textHintColor),
        const SizedBox(width: 4),
        Text(
          _formatLastSeen(device.lastSeen),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppTheme.textHintColor,
          ),
        ),
      ],
    );
  }

  /// Format lastSeen date
  String _formatLastSeen(DateTime? lastSeen) {
    if (lastSeen == null) return 'Mai';

    final diff = DateTime.now().difference(lastSeen);

    if (diff.inMinutes < 1) return 'Adesso';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min fa';
    if (diff.inHours < 24) return '${diff.inHours} ore fa';
    if (diff.inDays < 7) return '${diff.inDays} giorni fa';

    return '${lastSeen.day}/${lastSeen.month}/${lastSeen.year}';
  }

  /// Evaluate plant health based on thresholds
  _PlantHealth? _evaluateHealth(Telemetry telemetry, Map<String, double> thresholds) {
    final tempMin = thresholds['tempMin'] ?? 15;
    final tempMax = thresholds['tempMax'] ?? 30;
    final humidityMin = thresholds['humidityMin'] ?? 40;
    final humidityMax = thresholds['humidityMax'] ?? 80;
    final moistureMin = thresholds['moistureMin'] ?? 30;
    final moistureMax = thresholds['moistureMax'] ?? 70;

    final List<String> issues = [];
    int criticalCount = 0;
    int warningCount = 0;

    // Check temperature
    if (telemetry.temperature < tempMin - 5 || telemetry.temperature > tempMax + 5) {
      issues.add(telemetry.temperature < tempMin
          ? 'Temperatura troppo bassa'
          : 'Temperatura troppo alta');
      criticalCount++;
    } else if (telemetry.temperature < tempMin || telemetry.temperature > tempMax) {
      issues.add(telemetry.temperature < tempMin
          ? 'Temperatura bassa'
          : 'Temperatura alta');
      warningCount++;
    }

    // Check humidity
    if (telemetry.humidity < humidityMin - 15 || telemetry.humidity > humidityMax + 15) {
      issues.add(telemetry.humidity < humidityMin
          ? 'Umidità molto bassa'
          : 'Umidità molto alta');
      criticalCount++;
    } else if (telemetry.humidity < humidityMin || telemetry.humidity > humidityMax) {
      issues.add(telemetry.humidity < humidityMin
          ? 'Umidità bassa'
          : 'Umidità alta');
      warningCount++;
    }

    // Check moisture
    if (telemetry.moisture < moistureMin - 15) {
      issues.add('Terreno molto secco!');
      criticalCount++;
    } else if (telemetry.moisture > moistureMax + 15) {
      issues.add('Terreno troppo bagnato!');
      criticalCount++;
    } else if (telemetry.moisture < moistureMin) {
      issues.add('Terreno secco');
      warningCount++;
    } else if (telemetry.moisture > moistureMax) {
      issues.add('Terreno molto umido');
      warningCount++;
    }

    // Determine status
    if (criticalCount > 0) {
      return _PlantHealth(
        status: HealthStatus.critical,
        issues: issues,
        statusEmoji: '🚨',
        primaryMessage: issues.first,
      );
    } else if (warningCount > 0) {
      return _PlantHealth(
        status: HealthStatus.warning,
        issues: issues,
        statusEmoji: '⚠️',
        primaryMessage: issues.first,
      );
    } else {
      return _PlantHealth(
        status: HealthStatus.excellent,
        issues: [],
        statusEmoji: '🌟',
        primaryMessage: 'Tutto perfetto!',
      );
    }
  }

  Color _getStatusColor(HealthStatus? status) {
    if (!device.isOnline) return Colors.grey;

    switch (status) {
      case HealthStatus.excellent:
        return AppTheme.healthExcellent;
      case HealthStatus.good:
        return AppTheme.healthGood;
      case HealthStatus.warning:
        return AppTheme.healthWarning;
      case HealthStatus.critical:
        return AppTheme.healthCritical;
      case HealthStatus.unknown:
      case null:
        return Colors.grey;
    }
  }

  String _getStatusText(HealthStatus? status) {
    if (!device.isOnline) return 'Offline';

    switch (status) {
      case HealthStatus.excellent:
        return 'Eccellente';
      case HealthStatus.good:
        return 'Buono';
      case HealthStatus.warning:
        return 'Attenzione';
      case HealthStatus.critical:
        return 'Critico';
      case HealthStatus.unknown:
      case null:
        return 'N/D';
    }
  }
}

// ============= Internal Models =============

enum HealthStatus { excellent, good, warning, critical, unknown }

class _PlantHealth {
  final HealthStatus status;
  final List<String> issues;
  final String statusEmoji;
  final String primaryMessage;

  _PlantHealth({
    required this.status,
    required this.issues,
    required this.statusEmoji,
    required this.primaryMessage,
  });

  bool get hasIssues => issues.isNotEmpty;
}