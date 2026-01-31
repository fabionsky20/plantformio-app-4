part of 'ble_bloc.dart';

/// Base class for BLE events
abstract class BleEvent extends Equatable {
  const BleEvent();

  @override
  List<Object?> get props => [];
}

/// Check and request BLE permissions
class BleCheckPermissions extends BleEvent {
  const BleCheckPermissions();
}

/// Start scanning for PlantMonitor devices
class BleStartScan extends BleEvent {
  final int timeoutSeconds;

  const BleStartScan({this.timeoutSeconds = 15});

  @override
  List<Object?> get props => [timeoutSeconds];
}

/// Stop scanning
class BleStopScan extends BleEvent {
  const BleStopScan();
}

/// Connect to a device
class BleConnect extends BleEvent {
  final ScannedBleDevice device;

  const BleConnect(this.device);

  @override
  List<Object?> get props => [device];
}

/// Disconnect from device
class BleDisconnect extends BleEvent {
  const BleDisconnect();
}

/// Ping device to check connection
class BlePingDevice extends BleEvent {
  const BlePingDevice();
}

/// Send configuration to device
class BleSendConfiguration extends BleEvent {
  final String ssid;
  final String password;
  final PlantType plantType;
  final int deviceId;
  final PlantThresholds? customThresholds;

  const BleSendConfiguration({
    required this.ssid,
    required this.password,
    required this.plantType,
    required this.deviceId,
    this.customThresholds,
  });

  @override
  List<Object?> get props => [ssid, password, plantType, deviceId, customThresholds];
}

/// Test WiFi connection without saving
class BleTestWifi extends BleEvent {
  final String ssid;
  final String password;

  const BleTestWifi({
    required this.ssid,
    required this.password,
  });

  @override
  List<Object?> get props => [ssid, password];
}

/// Reset device configuration
class BleResetDevice extends BleEvent {
  const BleResetDevice();
}

/// Reset BLoC state
class BleReset extends BleEvent {
  const BleReset();
}

// ============= Internal Events =============

class _BleScanResultsUpdated extends BleEvent {
  final List<ScannedBleDevice> devices;

  const _BleScanResultsUpdated(this.devices);

  @override
  List<Object?> get props => [devices];
}

class _BleConnectionStateChanged extends BleEvent {
  final BleConnectionState connectionState;

  const _BleConnectionStateChanged(this.connectionState);

  @override
  List<Object?> get props => [connectionState];
}

class _BleStatusUpdateReceived extends BleEvent {
  final BleStatusUpdate statusUpdate;

  const _BleStatusUpdateReceived(this.statusUpdate);

  @override
  List<Object?> get props => [statusUpdate];
}
