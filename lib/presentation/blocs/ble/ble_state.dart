part of 'ble_bloc.dart';

/// BLE operation status
enum BleStatus {
  initial,
  checkingPermissions,
  permissionsGranted,
  permissionsDenied,
  bluetoothDisabled,
  scanning,
  scanComplete,
  connecting,
  connected,
  disconnected,
  sendingConfiguration,
  configurationSent,
  configurationFailed,
  error,
}

/// State for BLE operations
class BleState extends Equatable {
  final BleStatus status;
  final List<ScannedBleDevice> scannedDevices;
  final ScannedBleDevice? selectedDevice;
  final String? errorMessage;
  final BleConfigResult? configurationResult;
  final BleStatusUpdate? lastStatusUpdate;
  final BlePongMessage? deviceInfo;

  const BleState({
    this.status = BleStatus.initial,
    this.scannedDevices = const [],
    this.selectedDevice,
    this.errorMessage,
    this.configurationResult,
    this.lastStatusUpdate,
    this.deviceInfo,
  });

  BleState copyWith({
    BleStatus? status,
    List<ScannedBleDevice>? scannedDevices,
    ScannedBleDevice? selectedDevice,
    String? errorMessage,
    BleConfigResult? configurationResult,
    BleStatusUpdate? lastStatusUpdate,
    BlePongMessage? deviceInfo,
    bool clearError = false,
    bool clearSelectedDevice = false,
  }) {
    return BleState(
      status: status ?? this.status,
      scannedDevices: scannedDevices ?? this.scannedDevices,
      selectedDevice: clearSelectedDevice ? null : (selectedDevice ?? this.selectedDevice),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      configurationResult: configurationResult ?? this.configurationResult,
      lastStatusUpdate: lastStatusUpdate ?? this.lastStatusUpdate,
      deviceInfo: deviceInfo ?? this.deviceInfo,
    );
  }

  /// Whether scanning is in progress
  bool get isScanning => status == BleStatus.scanning;

  /// Whether connected to a device
  bool get isConnected => status == BleStatus.connected;

  /// Whether configuration was sent successfully
  bool get isConfigured => status == BleStatus.configurationSent;

  /// Whether there's an error
  bool get hasError => status == BleStatus.error || status == BleStatus.configurationFailed;

  /// Whether permissions are granted
  bool get hasPermissions =>
      status == BleStatus.permissionsGranted ||
          status == BleStatus.scanning ||
          status == BleStatus.scanComplete ||
          status == BleStatus.connecting ||
          status == BleStatus.connected ||
          status == BleStatus.sendingConfiguration ||
          status == BleStatus.configurationSent;

  /// Get scanned PlantMonitor devices only
  List<ScannedBleDevice> get plantMonitorDevices =>
      scannedDevices.where((d) => d.isPlantMonitor).toList();

  /// Current WiFi connection progress (0-100)
  int? get wifiProgress => lastStatusUpdate?.progress;

  /// Current status state from device
  String? get deviceState => lastStatusUpdate?.state;

  @override
  List<Object?> get props => [
    status,
    scannedDevices,
    selectedDevice,
    errorMessage,
    configurationResult,
    lastStatusUpdate,
    deviceInfo,
  ];
}
