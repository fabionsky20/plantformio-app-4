import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants/ble_constants.dart';
import '../core/errors/exceptions.dart';
import '../domain/entities/device.dart';
import '../domain/entities/plant_type.dart';

/// Service for BLE communication with PlantMonitor ESP32 devices
class BleService {
  final Logger _logger = Logger();

  // PlantMonitor Identification
  static const int plantMonitorManufacturerId = 0xE947;
  static const List<int> plantMonitorMagicBytes = [0xA7, 0x3B, 0x01];

  // Current state
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _rxCharacteristic;
  BluetoothCharacteristic? _txCharacteristic;
  StreamSubscription? _notificationSubscription;
  StreamSubscription? _scanSubscription;
  StreamSubscription? _connectionSubscription;

  // Streams
  final _scanResultsController = StreamController<List<ScannedBleDevice>>.broadcast();
  final _connectionStateController = StreamController<BleConnectionState>.broadcast();
  final _responseController = StreamController<BleMessage>.broadcast();
  final _statusController = StreamController<BleStatusUpdate>.broadcast();

  Stream<List<ScannedBleDevice>> get scanResults => _scanResultsController.stream;
  Stream<BleConnectionState> get connectionState => _connectionStateController.stream;
  Stream<BleMessage> get responses => _responseController.stream;
  Stream<BleStatusUpdate> get statusUpdates => _statusController.stream;

  bool get isConnected => _connectedDevice != null;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  // ============= Permissions =============

  Future<bool> checkAndRequestPermissions() async {
    if (await FlutterBluePlus.isSupported == false) {
      throw const BleNotAvailableException();
    }

    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    bool allGranted = statuses.values.every(
          (status) => status.isGranted || status.isLimited,
    );

    if (!allGranted) {
      _logger.w('BLE permissions not fully granted: $statuses');
      throw const BlePermissionDeniedException();
    }

    return true;
  }

  Future<bool> isBluetoothEnabled() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }

  Future<void> requestEnableBluetooth() async {
    await FlutterBluePlus.turnOn();
  }

  // ============= Scanning =============

  Future<void> startScan({Duration timeout = const Duration(seconds: 15)}) async {
    _logger.i('Starting BLE scan for PlantMonitor devices...');

    final state = await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on) {
      throw const BleDisabledException();
    }

    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();

    final Map<String, ScannedBleDevice> devices = {};

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (final result in results) {
        final deviceId = result.device.remoteId.str;
        final deviceName = result.device.platformName;

        if (_isPlantMonitorDevice(result)) {
          _logger.i('✅ Found PlantMonitor: $deviceName ($deviceId)');

          devices[deviceId] = ScannedBleDevice(
            id: deviceId,
            name: deviceName.isNotEmpty ? deviceName : 'PlantMonitor',
            rssi: result.rssi,
            isPlantMonitor: true,
          );

          _scanResultsController.add(devices.values.toList());
        }
      }
    });

    await FlutterBluePlus.startScan(
      timeout: timeout,
      androidUsesFineLocation: true,
    );
  }

  bool _isPlantMonitorDevice(ScanResult result) {
    final mfgData = result.advertisementData.manufacturerData;

    if (mfgData.containsKey(plantMonitorManufacturerId)) {
      final data = mfgData[plantMonitorManufacturerId]!;

      if (data.length >= plantMonitorMagicBytes.length) {
        bool matches = true;
        for (int i = 0; i < plantMonitorMagicBytes.length; i++) {
          if (data[i] != plantMonitorMagicBytes[i]) {
            matches = false;
            break;
          }
        }
        if (matches) return true;
      }
      return true;
    }

    return false;
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    _scanSubscription = null;
    _logger.i('BLE scan stopped');
  }

  bool get isScanning => FlutterBluePlus.isScanningNow;

  // ============= Connection =============

  Future<void> connect(String deviceId) async {
    _logger.i('Connecting to device: $deviceId');
    _connectionStateController.add(BleConnectionState.connecting);

    try {
      final device = BluetoothDevice.fromId(deviceId);

      await device.connect(
        timeout: const Duration(seconds: BleConstants.connectionTimeoutSeconds),
        autoConnect: false,
      );

      _connectedDevice = device;

      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnection();
        }
      });

      await _discoverServices(device);

      _connectionStateController.add(BleConnectionState.connected);
      _logger.i('Connected to device: $deviceId');
    } catch (e) {
      _logger.e('Failed to connect: $e');
      _connectionStateController.add(BleConnectionState.disconnected);
      throw BleConnectionException(
        message: 'Impossibile connettersi al dispositivo',
        originalError: e,
      );
    }
  }

  Future<void> _discoverServices(BluetoothDevice device) async {
    _logger.i('Discovering services...');

    final services = await device.discoverServices();

    BluetoothService? uartService;
    for (final service in services) {
      if (service.uuid.toString().toLowerCase() == BleConstants.serviceUuid.toLowerCase()) {
        uartService = service;
        break;
      }
    }

    if (uartService == null) {
      throw const BleServiceNotFoundException(message: 'Servizio UART non trovato');
    }

    for (final characteristic in uartService.characteristics) {
      final uuid = characteristic.uuid.toString().toLowerCase();

      if (uuid == BleConstants.rxCharacteristicUuid.toLowerCase()) {
        _rxCharacteristic = characteristic;
        _logger.i('Found RX characteristic');
      } else if (uuid == BleConstants.txCharacteristicUuid.toLowerCase()) {
        _txCharacteristic = characteristic;
        _logger.i('Found TX characteristic');
        await _subscribeToNotifications(characteristic);
      }
    }

    if (_rxCharacteristic == null) {
      throw const BleServiceNotFoundException(message: 'Caratteristica RX non trovata');
    }
  }

  Future<void> _subscribeToNotifications(BluetoothCharacteristic characteristic) async {
    await characteristic.setNotifyValue(true);

    _notificationSubscription = characteristic.onValueReceived.listen((value) {
      final response = utf8.decode(value);
      _logger.i('Received: $response');

      try {
        final json = jsonDecode(response) as Map<String, dynamic>;
        _handleIncomingMessage(json);
      } catch (e) {
        _logger.w('Failed to parse response: $e');
      }
    });
  }

  void _handleIncomingMessage(Map<String, dynamic> json) {
    final type = json['type'] as String?;

    switch (type) {
      case 'pong':
        _responseController.add(BlePongMessage.fromJson(json));
        break;
      case 'info':
        _responseController.add(BleInfoMessage.fromJson(json));
        break;
      case 'ack':
        _responseController.add(BleAckMessage.fromJson(json));
        break;
      case 'status':
        final status = BleStatusUpdate.fromJson(json);
        _statusController.add(status);
        break;
      case 'result':
        _responseController.add(BleResultMessage.fromJson(json));
        break;
      default:
        _logger.w('Unknown message type: $type');
    }
  }

  void _handleDisconnection() {
    _logger.i('Device disconnected');
    _cleanup();
    _connectionStateController.add(BleConnectionState.disconnected);
  }

  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
    }
    _cleanup();
  }

  void _cleanup() {
    _notificationSubscription?.cancel();
    _notificationSubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _connectedDevice = null;
    _rxCharacteristic = null;
    _txCharacteristic = null;
  }

  // ============= Commands =============

  Future<void> _sendCommand(Map<String, dynamic> command) async {
    if (_rxCharacteristic == null) {
      throw const BleServiceNotFoundException(message: 'Non connesso');
    }

    final json = jsonEncode(command);
    _logger.i('Sending: $json');

    await _rxCharacteristic!.write(
      utf8.encode(json),
      withoutResponse: false,
      timeout: BleConstants.writeTimeoutMs,
    );
  }

  /// Invia ping e attende pong
  Future<BlePongMessage> ping({Duration timeout = const Duration(seconds: 5)}) async {
    await _sendCommand({'cmd': 'ping'});

    final response = await _responseController.stream
        .where((msg) => msg is BlePongMessage)
        .first
        .timeout(timeout);

    return response as BlePongMessage;
  }

  /// Richiede info dispositivo
  Future<BleInfoMessage> getInfo({Duration timeout = const Duration(seconds: 5)}) async {
    await _sendCommand({'cmd': 'get_info'});

    final response = await _responseController.stream
        .where((msg) => msg is BleInfoMessage)
        .first
        .timeout(timeout);

    return response as BleInfoMessage;
  }

  /// Invia configurazione completa
  Future<BleConfigResult> sendConfiguration({
    required String ssid,
    required String password,
    required PlantType plantType,
    required int deviceId,
    PlantThresholds? customThresholds,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final thresholds = customThresholds ?? plantType.defaults;

    final params = [
      plantType.id,
      thresholds.tempMin,
      thresholds.tempMax,
      thresholds.humidityMin,
      thresholds.humidityMax,
      thresholds.moistureMin,
      thresholds.moistureMax,
      thresholds.lightHoursMin,
      deviceId,
    ];

    await _sendCommand({
      'cmd': 'config',
      'ssid': ssid,
      'pass': password,
      'params': params,
    });

    // Attendi ACK
    try {
      await _responseController.stream
          .where((msg) => msg is BleAckMessage && (msg).cmd == 'config')
          .first
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      return BleConfigResult(
        success: false,
        error: 'no_ack',
        message: 'Nessuna conferma dal dispositivo',
      );
    }

    // Attendi risultato finale
    try {
      final result = await _responseController.stream
          .where((msg) => msg is BleResultMessage && (msg).cmd == 'config')
          .first
          .timeout(timeout) as BleResultMessage;

      return BleConfigResult(
        success: result.success,
        error: result.error,
        message: result.message,
      );
    } on TimeoutException {
      return BleConfigResult(
        success: false,
        error: 'timeout',
        message: 'Timeout attesa risposta. Verifica se il dispositivo funziona.',
      );
    }
  }

  /// Testa connessione WiFi senza salvare
  Future<BleConfigResult> testWifi({
    required String ssid,
    required String password,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    await _sendCommand({
      'cmd': 'test_wifi',
      'ssid': ssid,
      'pass': password,
    });

    try {
      final result = await _responseController.stream
          .where((msg) => msg is BleResultMessage && (msg).cmd == 'test_wifi')
          .first
          .timeout(timeout) as BleResultMessage;

      return BleConfigResult(
        success: result.success,
        error: result.error,
        message: result.message,
      );
    } on TimeoutException {
      return BleConfigResult(
        success: false,
        error: 'timeout',
        message: 'Timeout test WiFi',
      );
    }
  }

  /// Resetta configurazione dispositivo
  Future<bool> resetDevice({Duration timeout = const Duration(seconds: 5)}) async {
    await _sendCommand({'cmd': 'reset'});

    try {
      final result = await _responseController.stream
          .where((msg) => msg is BleResultMessage && (msg).cmd == 'reset')
          .first
          .timeout(timeout) as BleResultMessage;

      return result.success;
    } catch (e) {
      return false;
    }
  }

  // ============= Cleanup =============

  void dispose() {
    stopScan();
    disconnect();
    _scanResultsController.close();
    _connectionStateController.close();
    _responseController.close();
    _statusController.close();
  }
}

// ============= Enums & Models =============

enum BleConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
}

/// Base class per messaggi BLE
abstract class BleMessage {
  final String type;
  const BleMessage(this.type);
}

/// Risposta PONG
class BlePongMessage extends BleMessage {
  final String fwVersion;
  final String hwVersion;
  final bool configured;

  BlePongMessage({
    required this.fwVersion,
    required this.hwVersion,
    required this.configured,
  }) : super('pong');

  factory BlePongMessage.fromJson(Map<String, dynamic> json) {
    return BlePongMessage(
      fwVersion: json['fw_version'] ?? 'unknown',
      hwVersion: json['hw_version'] ?? 'unknown',
      configured: json['configured'] ?? false,
    );
  }
}

/// Risposta INFO
class BleInfoMessage extends BleMessage {
  final String fwVersion;
  final int deviceId;
  final bool configured;
  final String? wifiSsid;
  final int? plantType;

  BleInfoMessage({
    required this.fwVersion,
    required this.deviceId,
    required this.configured,
    this.wifiSsid,
    this.plantType,
  }) : super('info');

  factory BleInfoMessage.fromJson(Map<String, dynamic> json) {
    return BleInfoMessage(
      fwVersion: json['fw_version'] ?? 'unknown',
      deviceId: json['device_id'] ?? 0,
      configured: json['configured'] ?? false,
      wifiSsid: json['wifi_ssid'],
      plantType: json['plant_type'],
    );
  }
}

/// ACK message
class BleAckMessage extends BleMessage {
  final String cmd;

  BleAckMessage({required this.cmd}) : super('ack');

  factory BleAckMessage.fromJson(Map<String, dynamic> json) {
    return BleAckMessage(cmd: json['cmd'] ?? '');
  }
}

/// Risultato operazione
class BleResultMessage extends BleMessage {
  final String cmd;
  final bool success;
  final String? error;
  final String? message;

  BleResultMessage({
    required this.cmd,
    required this.success,
    this.error,
    this.message,
  }) : super('result');

  factory BleResultMessage.fromJson(Map<String, dynamic> json) {
    return BleResultMessage(
      cmd: json['cmd'] ?? '',
      success: json['status'] == 'ok',
      error: json['error'],
      message: json['msg'],
    );
  }
}

/// Status update
class BleStatusUpdate {
  final String state;
  final int? progress;

  BleStatusUpdate({required this.state, this.progress});

  factory BleStatusUpdate.fromJson(Map<String, dynamic> json) {
    return BleStatusUpdate(
      state: json['state'] ?? 'unknown',
      progress: json['progress'],
    );
  }
}

/// Risultato configurazione
class BleConfigResult {
  final bool success;
  final String? error;
  final String? message;

  BleConfigResult({
    required this.success,
    this.error,
    this.message,
  });
}
