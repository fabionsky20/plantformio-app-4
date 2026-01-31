part of 'device_bloc.dart';

/// Device loading status
enum DeviceStatus {
  initial,
  loading,
  loaded,
  error,
}

/// History loading status
enum HistoryStatus {
  initial,
  loading,
  loaded,
  error,
}

/// State for device management
class DeviceState extends Equatable {
  final DeviceStatus status;
  final List<Device> devices;
  final Map<String, Telemetry> latestTelemetry;
  final String? errorMessage;

  // Detail view state
  final String? selectedDeviceId;
  final HistoryStatus historyStatus;
  final List<Telemetry> telemetryHistory;

  // Realtime state
  final String? realtimeDeviceId;
  final WebSocketState wsState;

  const DeviceState({
    this.status = DeviceStatus.initial,
    this.devices = const [],
    this.latestTelemetry = const {},
    this.errorMessage,
    this.selectedDeviceId,
    this.historyStatus = HistoryStatus.initial,
    this.telemetryHistory = const [],
    this.realtimeDeviceId,
    this.wsState = WebSocketState.disconnected,
  });

  DeviceState copyWith({
    DeviceStatus? status,
    List<Device>? devices,
    Map<String, Telemetry>? latestTelemetry,
    String? errorMessage,
    String? selectedDeviceId,
    HistoryStatus? historyStatus,
    List<Telemetry>? telemetryHistory,
    String? realtimeDeviceId,
    WebSocketState? wsState,
    bool clearError = false,
  }) {
    return DeviceState(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      latestTelemetry: latestTelemetry ?? this.latestTelemetry,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedDeviceId: selectedDeviceId ?? this.selectedDeviceId,
      historyStatus: historyStatus ?? this.historyStatus,
      telemetryHistory: telemetryHistory ?? this.telemetryHistory,
      realtimeDeviceId: realtimeDeviceId ?? this.realtimeDeviceId,
      wsState: wsState ?? this.wsState,
    );
  }

  /// Get device by ID
  Device? getDevice(String deviceId) {
    try {
      return devices.firstWhere((d) => d.deviceId == deviceId);
    } catch (_) {
      return null;
    }
  }

  /// Get telemetry for a device
  Telemetry? getTelemetry(String deviceId) {
    return latestTelemetry[deviceId];
  }

  /// Get currently selected device
  Device? get selectedDevice {
    if (selectedDeviceId == null) return null;
    return getDevice(selectedDeviceId!);
  }

  /// Number of online devices
  int get onlineCount =>
      devices.where((d) => latestTelemetry.containsKey(d.deviceId)).length;

  /// Whether WebSocket is connected
  bool get isRealtimeConnected => wsState == WebSocketState.connected;

  @override
  List<Object?> get props => [
    status,
    devices,
    latestTelemetry,
    errorMessage,
    selectedDeviceId,
    historyStatus,
    telemetryHistory,
    realtimeDeviceId,
    wsState,
  ];
}