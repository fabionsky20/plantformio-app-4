import 'package:equatable/equatable.dart';

/// Device connection status
enum DeviceConnectionStatus {
  online,
  offline,
  configuring,
  error,
}

/// Represents a PlantMonitor device
class Device extends Equatable {
  final String deviceId;
  final String installationId;
  final String name;
  final int plantTypeId;
  final String? plantTypeName;
  final String? plantEmoji;
  final DeviceConnectionStatus status;
  final DateTime? lastSeen;
  final Map<String, double>? thresholds;
  final String? wifiSsid;

  const Device({
    required this.deviceId,
    required this.installationId,
    required this.name,
    required this.plantTypeId,
    this.plantTypeName,
    this.plantEmoji,
    this.status = DeviceConnectionStatus.offline,
    this.lastSeen,
    this.thresholds,
    this.wifiSsid,
  });

  /// Create a copy with some fields changed
  Device copyWith({
    String? deviceId,
    String? installationId,
    String? name,
    int? plantTypeId,
    String? plantTypeName,
    String? plantEmoji,
    DeviceConnectionStatus? status,
    DateTime? lastSeen,
    Map<String, double>? thresholds,
    String? wifiSsid,
  }) {
    return Device(
      deviceId: deviceId ?? this.deviceId,
      installationId: installationId ?? this.installationId,
      name: name ?? this.name,
      plantTypeId: plantTypeId ?? this.plantTypeId,
      plantTypeName: plantTypeName ?? this.plantTypeName,
      plantEmoji: plantEmoji ?? this.plantEmoji,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
      thresholds: thresholds ?? this.thresholds,
      wifiSsid: wifiSsid ?? this.wifiSsid,
    );
  }

  /// Whether the device is currently online
  bool get isOnline => status == DeviceConnectionStatus.online;

  /// Display name with emoji
  String get displayName => plantEmoji != null ? '$plantEmoji $name' : name;

  /// Formatted device ID for MQTT topic (e.g., esp32_001)
  String get mqttDeviceId => 'esp32_${deviceId.padLeft(3, '0')}';

  @override
  List<Object?> get props => [
    deviceId,
    installationId,
    name,
    plantTypeId,
    plantTypeName,
    plantEmoji,
    status,
    lastSeen,
    thresholds,
    wifiSsid,
  ];
}

/// Scanned BLE device (before configuration)
class ScannedBleDevice extends Equatable {
  final String id;
  final String name;
  final int rssi;
  final bool isPlantMonitor;

  const ScannedBleDevice({
    required this.id,
    required this.name,
    required this.rssi,
    this.isPlantMonitor = false,
  });

  /// Signal strength description
  String get signalStrength {
    if (rssi >= -50) return 'Eccellente';
    if (rssi >= -60) return 'Buono';
    if (rssi >= -70) return 'Discreto';
    return 'Debole';
  }

  @override
  List<Object?> get props => [id, name, rssi, isPlantMonitor];
}