import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/device.dart';
import '../../../domain/entities/telemetry.dart';
import '../../../domain/entities/plant_type.dart';
import '../../../services/api_service.dart';

part 'device_event.dart';
part 'device_state.dart';

/// BLoC for managing devices and telemetry data
class DeviceBloc extends Bloc<DeviceEvent, DeviceState> {
  final ApiService _apiService;

  StreamSubscription? _telemetrySubscription;
  StreamSubscription? _connectionSubscription;

  DeviceBloc({
    required ApiService apiService,
  })  : _apiService = apiService,
        super(const DeviceState()) {
    on<DeviceLoadAll>(_onLoadAll);
    on<DeviceAdd>(_onAdd);
    on<DeviceRemove>(_onRemove);
    on<DeviceSelect>(_onSelect);
    on<DeviceLoadHistory>(_onLoadHistory);
    on<DeviceConnectRealtime>(_onConnectRealtime);
    on<DeviceDisconnectRealtime>(_onDisconnectRealtime);
    on<_DeviceRealtimeUpdate>(_onRealtimeUpdate);
    on<_DeviceConnectionStateChanged>(_onConnectionStateChanged);
  }

  Future<void> _onLoadAll(
      DeviceLoadAll event,
      Emitter<DeviceState> emit,
      ) async {
    emit(state.copyWith(status: DeviceStatus.loading));

    final result = await _apiService.getDevices();

    if (result.isSuccess) {
      emit(state.copyWith(
        status: DeviceStatus.loaded,
        devices: result.data!,
      ));
    } else {
      emit(state.copyWith(
        status: DeviceStatus.error,
        errorMessage: result.error,
      ));
    }
  }

  Future<void> _onAdd(
      DeviceAdd event,
      Emitter<DeviceState> emit,
      ) async {
    final result = await _apiService.registerDevice(
      deviceId: event.deviceId,
      installationId: event.installationId,
      name: event.name,
      plantType: event.plantType,
      customThresholds: event.customThresholds,
      wifiSsid: event.wifiSsid,
    );

    if (result.isSuccess) {
      final updatedDevices = [...state.devices, result.data!];
      emit(state.copyWith(devices: updatedDevices));
    } else {
      emit(state.copyWith(errorMessage: result.error));
    }
  }

  Future<void> _onRemove(
      DeviceRemove event,
      Emitter<DeviceState> emit,
      ) async {
    final result = await _apiService.deleteDevice(event.deviceId);

    if (result.isSuccess) {
      final updatedDevices =
      state.devices.where((d) => d.deviceId != event.deviceId).toList();

      final updatedTelemetry = Map<String, Telemetry>.from(state.latestTelemetry)
        ..remove(event.deviceId);

      emit(state.copyWith(
        devices: updatedDevices,
        latestTelemetry: updatedTelemetry,
      ));
    } else {
      emit(state.copyWith(errorMessage: result.error));
    }
  }

  void _onSelect(
      DeviceSelect event,
      Emitter<DeviceState> emit,
      ) {
    emit(state.copyWith(selectedDeviceId: event.deviceId));
  }

  Future<void> _onLoadHistory(
      DeviceLoadHistory event,
      Emitter<DeviceState> emit,
      ) async {
    emit(state.copyWith(historyStatus: HistoryStatus.loading));

    final result = await _apiService.getTelemetryHistory(
      deviceId: event.deviceId,
      hours: event.hours,
    );

    if (result.isSuccess) {
      emit(state.copyWith(
        historyStatus: HistoryStatus.loaded,
        telemetryHistory: result.data!,
      ));
    } else {
      emit(state.copyWith(
        historyStatus: HistoryStatus.error,
        errorMessage: result.error,
      ));
    }
  }

  void _onConnectRealtime(
      DeviceConnectRealtime event,
      Emitter<DeviceState> emit,
      ) {
    _telemetrySubscription?.cancel();
    _telemetrySubscription = _apiService.telemetryStream.listen((telemetry) {
      add(_DeviceRealtimeUpdate(telemetry));
    });

    _connectionSubscription?.cancel();
    _connectionSubscription = _apiService.connectionState.listen((wsState) {
      add(_DeviceConnectionStateChanged(wsState));
    });

    _apiService.connectWebSocket(event.deviceId);

    emit(state.copyWith(realtimeDeviceId: event.deviceId));
  }

  void _onDisconnectRealtime(
      DeviceDisconnectRealtime event,
      Emitter<DeviceState> emit,
      ) {
    _telemetrySubscription?.cancel();
    _connectionSubscription?.cancel();
    _apiService.disconnectWebSocket();

    emit(state.copyWith(
      realtimeDeviceId: null,
      wsState: WebSocketState.disconnected,
    ));
  }

  void _onRealtimeUpdate(
      _DeviceRealtimeUpdate event,
      Emitter<DeviceState> emit,
      ) {
    final telemetry = Telemetry(
      deviceId: event.telemetry.deviceId,
      timestamp: event.telemetry.timestamp,
      temperature: event.telemetry.temperature,
      humidity: event.telemetry.humidity,
      moisture: event.telemetry.moisture,
      lightDetected: event.telemetry.lightDetected,
      deviceStatus: 'ok',
    );

    final updatedTelemetry = Map<String, Telemetry>.from(state.latestTelemetry)
      ..[event.telemetry.deviceId] = telemetry;

    List<Telemetry> updatedHistory = state.telemetryHistory;
    if (state.selectedDeviceId == event.telemetry.deviceId) {
      updatedHistory = [telemetry, ...state.telemetryHistory];
      if (updatedHistory.length > 500) {
        updatedHistory = updatedHistory.sublist(0, 500);
      }
    }

    final updatedDevices = state.devices.map((d) {
      if (d.deviceId == event.telemetry.deviceId) {
        return d.copyWith(
          status: DeviceConnectionStatus.online,
          lastSeen: event.telemetry.timestamp,
        );
      }
      return d;
    }).toList();

    emit(state.copyWith(
      devices: updatedDevices,
      latestTelemetry: updatedTelemetry,
      telemetryHistory: updatedHistory,
    ));
  }

  void _onConnectionStateChanged(
      _DeviceConnectionStateChanged event,
      Emitter<DeviceState> emit,
      ) {
    emit(state.copyWith(wsState: event.state));
  }

  @override
  Future<void> close() {
    _telemetrySubscription?.cancel();
    _connectionSubscription?.cancel();
    _apiService.disconnectWebSocket();
    return super.close();
  }
}