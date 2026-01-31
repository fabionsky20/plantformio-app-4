part of 'device_bloc.dart';

/// Base class for device events
abstract class DeviceEvent extends Equatable {
  const DeviceEvent();

  @override
  List<Object?> get props => [];
}

/// Load all devices from backend
class DeviceLoadAll extends DeviceEvent {
  const DeviceLoadAll();
}

/// Add a new device (after BLE configuration)
class DeviceAdd extends DeviceEvent {
  final String deviceId;
  final String installationId;
  final String name;
  final PlantType plantType;
  final PlantThresholds? customThresholds;
  final String? wifiSsid;

  const DeviceAdd({
    required this.deviceId,
    required this.installationId,
    required this.name,
    required this.plantType,
    this.customThresholds,
    this.wifiSsid,
  });

  @override
  List<Object?> get props =>
      [deviceId, installationId, name, plantType, customThresholds, wifiSsid];
}

/// Remove a device
class DeviceRemove extends DeviceEvent {
  final String deviceId;

  const DeviceRemove(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// Select a device (for detail view)
class DeviceSelect extends DeviceEvent {
  final String deviceId;

  const DeviceSelect(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// Load telemetry history for a device
class DeviceLoadHistory extends DeviceEvent {
  final String deviceId;
  final int hours;

  const DeviceLoadHistory({
    required this.deviceId,
    this.hours = 24,
  });

  @override
  List<Object?> get props => [deviceId, hours];
}

/// Connect to WebSocket for realtime updates
class DeviceConnectRealtime extends DeviceEvent {
  final String deviceId;

  const DeviceConnectRealtime(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// Disconnect from WebSocket
class DeviceDisconnectRealtime extends DeviceEvent {
  const DeviceDisconnectRealtime();
}

// ============= Internal Events =============

class _DeviceRealtimeUpdate extends DeviceEvent {
  final RealtimeTelemetry telemetry;

  const _DeviceRealtimeUpdate(this.telemetry);

  @override
  List<Object?> get props => [telemetry];
}

class _DeviceConnectionStateChanged extends DeviceEvent {
  final WebSocketState state;

  const _DeviceConnectionStateChanged(this.state);

  @override
  List<Object?> get props => [state];
}