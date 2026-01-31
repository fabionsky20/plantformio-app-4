import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/device.dart';
import '../../../domain/entities/plant_type.dart';
import '../../../services/ble_service.dart';

part 'ble_event.dart';
part 'ble_state.dart';

/// BLoC for managing BLE operations during device setup
class BleBloc extends Bloc<BleEvent, BleState> {
  final BleService _bleService;

  StreamSubscription? _scanSubscription;
  StreamSubscription? _connectionSubscription;
  StreamSubscription? _statusSubscription;

  BleBloc({
    required BleService bleService,
  })  : _bleService = bleService,
        super(const BleState()) {
    on<BleCheckPermissions>(_onCheckPermissions);
    on<BleStartScan>(_onStartScan);
    on<BleStopScan>(_onStopScan);
    on<BleConnect>(_onConnect);
    on<BleDisconnect>(_onDisconnect);
    on<BlePingDevice>(_onPingDevice);
    on<BleSendConfiguration>(_onSendConfiguration);
    on<BleTestWifi>(_onTestWifi);
    on<BleResetDevice>(_onResetDevice);
    on<BleReset>(_onReset);
    on<_BleScanResultsUpdated>(_onScanResultsUpdated);
    on<_BleConnectionStateChanged>(_onConnectionStateChanged);
    on<_BleStatusUpdateReceived>(_onStatusUpdateReceived);
  }

  Future<void> _onCheckPermissions(
      BleCheckPermissions event,
      Emitter<BleState> emit,
      ) async {
    emit(state.copyWith(status: BleStatus.checkingPermissions, clearError: true));

    try {
      await _bleService.checkAndRequestPermissions();

      final bluetoothEnabled = await _bleService.isBluetoothEnabled();

      if (!bluetoothEnabled) {
        emit(state.copyWith(
          status: BleStatus.bluetoothDisabled,
          errorMessage: 'Bluetooth disattivato',
        ));
        return;
      }

      emit(state.copyWith(status: BleStatus.permissionsGranted));
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.permissionsDenied,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onStartScan(
      BleStartScan event,
      Emitter<BleState> emit,
      ) async {
    emit(state.copyWith(
      status: BleStatus.scanning,
      scannedDevices: [],
      clearError: true,
    ));

    // Subscribe to scan results
    _scanSubscription?.cancel();
    _scanSubscription = _bleService.scanResults.listen((devices) {
      add(_BleScanResultsUpdated(devices));
    });

    try {
      await _bleService.startScan(
        timeout: Duration(seconds: event.timeoutSeconds),
      );

      // Scan completed
      emit(state.copyWith(status: BleStatus.scanComplete));
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onScanResultsUpdated(
      _BleScanResultsUpdated event,
      Emitter<BleState> emit,
      ) {
    emit(state.copyWith(scannedDevices: event.devices));
  }

  Future<void> _onStopScan(
      BleStopScan event,
      Emitter<BleState> emit,
      ) async {
    await _bleService.stopScan();
    _scanSubscription?.cancel();
    emit(state.copyWith(status: BleStatus.scanComplete));
  }

  Future<void> _onConnect(
      BleConnect event,
      Emitter<BleState> emit,
      ) async {
    emit(state.copyWith(
      status: BleStatus.connecting,
      selectedDevice: event.device,
      clearError: true,
    ));

    // Subscribe to connection state
    _connectionSubscription?.cancel();
    _connectionSubscription = _bleService.connectionState.listen((connState) {
      add(_BleConnectionStateChanged(connState));
    });

    // Subscribe to status updates from device
    _statusSubscription?.cancel();
    _statusSubscription = _bleService.statusUpdates.listen((statusUpdate) {
      add(_BleStatusUpdateReceived(statusUpdate));
    });

    try {
      await _bleService.connect(event.device.id);
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.error,
        errorMessage: 'Impossibile connettersi: ${e.toString()}',
      ));
    }
  }

  void _onConnectionStateChanged(
      _BleConnectionStateChanged event,
      Emitter<BleState> emit,
      ) {
    switch (event.connectionState) {
      case BleConnectionState.connected:
        emit(state.copyWith(status: BleStatus.connected));
        break;
      case BleConnectionState.disconnected:
      // Don't change status if configuration was successful
        if (state.status != BleStatus.configurationSent) {
          emit(state.copyWith(status: BleStatus.disconnected));
        }
        break;
      case BleConnectionState.connecting:
        emit(state.copyWith(status: BleStatus.connecting));
        break;
      case BleConnectionState.disconnecting:
        break;
    }
  }

  void _onStatusUpdateReceived(
      _BleStatusUpdateReceived event,
      Emitter<BleState> emit,
      ) {
    emit(state.copyWith(lastStatusUpdate: event.statusUpdate));
  }

  Future<void> _onDisconnect(
      BleDisconnect event,
      Emitter<BleState> emit,
      ) async {
    await _bleService.disconnect();
    _connectionSubscription?.cancel();
    _statusSubscription?.cancel();
    emit(state.copyWith(
      status: BleStatus.disconnected,
      clearSelectedDevice: true,
    ));
  }

  Future<void> _onPingDevice(
      BlePingDevice event,
      Emitter<BleState> emit,
      ) async {
    try {
      final pong = await _bleService.ping();
      emit(state.copyWith(deviceInfo: pong));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Ping fallito: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSendConfiguration(
      BleSendConfiguration event,
      Emitter<BleState> emit,
      ) async {
    emit(state.copyWith(
      status: BleStatus.sendingConfiguration,
      clearError: true,
    ));

    try {
      final result = await _bleService.sendConfiguration(
        ssid: event.ssid,
        password: event.password,
        plantType: event.plantType,
        deviceId: event.deviceId,
        customThresholds: event.customThresholds,
      );

      if (result.success) {
        emit(state.copyWith(
          status: BleStatus.configurationSent,
          configurationResult: result,
        ));
      } else {
        emit(state.copyWith(
          status: BleStatus.configurationFailed,
          errorMessage: result.message ?? 'Configurazione fallita',
          configurationResult: result,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.error,
        errorMessage: 'Errore invio configurazione: ${e.toString()}',
      ));
    }
  }

  Future<void> _onTestWifi(
      BleTestWifi event,
      Emitter<BleState> emit,
      ) async {
    emit(state.copyWith(
      status: BleStatus.sendingConfiguration,
      clearError: true,
    ));

    try {
      final result = await _bleService.testWifi(
        ssid: event.ssid,
        password: event.password,
      );

      if (result.success) {
        // Return to connected state after successful test
        emit(state.copyWith(
          status: BleStatus.connected,
          configurationResult: result,
        ));
      } else {
        emit(state.copyWith(
          status: BleStatus.connected,
          errorMessage: result.message ?? 'Test WiFi fallito',
          configurationResult: result,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.connected,
        errorMessage: 'Errore test WiFi: ${e.toString()}',
      ));
    }
  }

  Future<void> _onResetDevice(
      BleResetDevice event,
      Emitter<BleState> emit,
      ) async {
    try {
      final success = await _bleService.resetDevice();
      if (success) {
        emit(state.copyWith(clearError: true));
      } else {
        emit(state.copyWith(errorMessage: 'Reset fallito'));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Errore reset: ${e.toString()}'));
    }
  }

  Future<void> _onReset(
      BleReset event,
      Emitter<BleState> emit,
      ) async {
    await _bleService.stopScan();
    await _bleService.disconnect();
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _statusSubscription?.cancel();
    emit(const BleState());
  }

  @override
  Future<void> close() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _statusSubscription?.cancel();
    return super.close();
  }
}
