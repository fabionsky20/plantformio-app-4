import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/constants/api_constants.dart';
import '../domain/entities/device.dart';
import '../domain/entities/plant_type.dart';
import '../domain/entities/telemetry.dart';

/// Service for communicating with the Oracle backend
class ApiService {
  final Logger _logger = Logger();
  final Dio _dio;

  WebSocketChannel? _wsChannel;
  StreamSubscription? _wsSubscription;

  final _telemetryController = StreamController<RealtimeTelemetry>.broadcast();
  final _connectionStateController = StreamController<WebSocketState>.broadcast();

  String? _currentDeviceId;
  bool _isConnected = false;
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  Stream<RealtimeTelemetry> get telemetryStream => _telemetryController.stream;
  Stream<WebSocketState> get connectionState => _connectionStateController.stream;
  bool get isConnected => _isConnected;

  ApiService({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    );

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => _logger.d(obj.toString()),
    ));
  }

  // ============= Device Registration =============

  Future<ApiResult<Device>> registerDevice({
    required String deviceId,
    required String installationId,
    required String name,
    required PlantType plantType,
    PlantThresholds? customThresholds,
    String? wifiSsid,
  }) async {
    try {
      final thresholds = customThresholds ?? plantType.defaults;

      final response = await _dio.post('/devices', data: {
        'deviceId': deviceId,
        'installationId': installationId,
        'name': name,
        'plantTypeId': plantType.id,
        'plantTypeName': plantType.name,
        'plantEmoji': plantType.emoji,
        'thresholds': {
          'tempMin': thresholds.tempMin,
          'tempMax': thresholds.tempMax,
          'humidityMin': thresholds.humidityMin,
          'humidityMax': thresholds.humidityMax,
          'moistureMin': thresholds.moistureMin,
          'moistureMax': thresholds.moistureMax,
          'lightHoursMin': thresholds.lightHoursMin,
        },
        'wifiSsid': wifiSsid,
      });

      return ApiResult.success(_parseDevice(response.data));
    } on DioException catch (e) {
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  Future<ApiResult<List<Device>>> getDevices() async {
    try {
      final response = await _dio.get('/devices');
      final devices = (response.data as List).map((json) => _parseDevice(json)).toList();
      return ApiResult.success(devices);
    } on DioException catch (e) {
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  Future<ApiResult<Device>> getDevice(String deviceId) async {
    try {
      final response = await _dio.get('/devices/$deviceId');
      return ApiResult.success(_parseDevice(response.data));
    } on DioException catch (e) {
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  Future<ApiResult<void>> deleteDevice(String deviceId) async {
    try {
      await _dio.delete('/devices/$deviceId');
      return ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  // ============= Telemetry History =============

  Future<ApiResult<List<Telemetry>>> getTelemetryHistory({
    required String deviceId,
    int hours = 24,
  }) async {
    try {
      final response = await _dio.get(
        '/devices/$deviceId/history',
        queryParameters: {'hours': hours},
      );
      final telemetryList = (response.data as List)
          .map((json) => _parseTelemetry(json, deviceId))
          .toList();
      return ApiResult.success(telemetryList);
    } on DioException catch (e) {
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  Future<ApiResult<Telemetry?>> getLatestTelemetry(String deviceId) async {
    try {
      final response = await _dio.get('/devices/$deviceId/latest');
      if (response.data == null) return ApiResult.success(null);
      return ApiResult.success(_parseTelemetry(response.data, deviceId));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return ApiResult.success(null);
      return ApiResult.error(_handleDioError(e));
    } catch (e) {
      return ApiResult.error('Errore: $e');
    }
  }

  // ============= WebSocket Realtime =============

  void connectWebSocket(String deviceId) {
    if (_currentDeviceId == deviceId && _isConnected) {
      _logger.i('Already connected to WebSocket for $deviceId');
      return;
    }
    disconnectWebSocket();
    _currentDeviceId = deviceId;
    _connect();
  }

  void _connect() {
    if (_currentDeviceId == null) return;

    try {
      final wsUrl = '${ApiConstants.wsUrl}?deviceId=$_currentDeviceId';
      _logger.i('Connecting to WebSocket: $wsUrl');

      _wsChannel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _connectionStateController.add(WebSocketState.connecting);

      _wsSubscription = _wsChannel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
      );

      _isConnected = true;
      _connectionStateController.add(WebSocketState.connected);
      _logger.i('WebSocket connected');
      _startPingTimer();
    } catch (e) {
      _logger.e('WebSocket connection error: $e');
      _connectionStateController.add(WebSocketState.error);
      _scheduleReconnect();
    }
  }

  void _onMessage(dynamic message) {
    try {
      final json = jsonDecode(message as String) as Map<String, dynamic>;
      final type = json['type'] as String?;
      _logger.d('WS received: $type');

      if (type == 'telemetry') {
        final deviceId = json['deviceId'] as String;
        final data = json['data'] as Map<String, dynamic>;

        final telemetry = RealtimeTelemetry(
          deviceId: deviceId,
          timestamp: DateTime.parse(data['ts'] as String),
          temperature: (data['temperature'] as num?)?.toDouble() ?? 0,
          humidity: (data['humidity'] as num?)?.toDouble() ?? 0,
          moisture: (data['moisture'] as num?)?.toDouble() ?? 0,
          lightDetected: data['light'] as bool? ?? false,
        );
        _telemetryController.add(telemetry);
      }
    } catch (e) {
      _logger.e('Error parsing WS message: $e');
    }
  }

  void _onError(dynamic error) {
    _logger.e('WebSocket error: $error');
    _isConnected = false;
    _connectionStateController.add(WebSocketState.error);
    _scheduleReconnect();
  }

  void _onDone() {
    _logger.i('WebSocket closed');
    _isConnected = false;
    _connectionStateController.add(WebSocketState.disconnected);
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (_currentDeviceId != null) {
        _logger.i('Attempting WebSocket reconnect...');
        _connect();
      }
    });
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isConnected && _wsChannel != null) {
        try {
          _wsChannel!.sink.add(jsonEncode({'type': 'ping'}));
        } catch (e) {
          _logger.e('Ping error: $e');
        }
      }
    });
  }

  void disconnectWebSocket() {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _wsSubscription?.cancel();
    _wsChannel?.sink.close();
    _wsChannel = null;
    _isConnected = false;
    _currentDeviceId = null;
    _connectionStateController.add(WebSocketState.disconnected);
  }

  // ============= Parsing Helpers =============

  Device _parseDevice(Map<String, dynamic> json) {
    // Parse thresholds as Map<String, double>
    Map<String, double>? thresholds;
    if (json['thresholds'] != null) {
      final t = json['thresholds'] as Map<String, dynamic>;
      thresholds = {
        'tempMin': (t['tempMin'] as num?)?.toDouble() ?? 15,
        'tempMax': (t['tempMax'] as num?)?.toDouble() ?? 30,
        'humidityMin': (t['humidityMin'] as num?)?.toDouble() ?? 40,
        'humidityMax': (t['humidityMax'] as num?)?.toDouble() ?? 80,
        'moistureMin': (t['moistureMin'] as num?)?.toDouble() ?? 30,
        'moistureMax': (t['moistureMax'] as num?)?.toDouble() ?? 70,
        'lightHoursMin': (t['lightHoursMin'] as num?)?.toDouble() ?? 6,
      };
    }

    // Parse status
    DeviceConnectionStatus status;
    switch (json['status'] as String?) {
      case 'online':
        status = DeviceConnectionStatus.online;
        break;
      case 'configuring':
        status = DeviceConnectionStatus.configuring;
        break;
      case 'error':
        status = DeviceConnectionStatus.error;
        break;
      default:
        status = DeviceConnectionStatus.offline;
    }

    return Device(
      deviceId: json['deviceId'] as String? ?? '',
      installationId: json['installationId'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      plantTypeId: json['plantTypeId'] as int? ?? 0,
      plantTypeName: json['plantTypeName'] as String?,
      plantEmoji: json['plantEmoji'] as String?,
      thresholds: thresholds,
      wifiSsid: json['wifiSsid'] as String?,
      status: status,
      lastSeen: json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'] as String)
          : null,
    );
  }

  Telemetry _parseTelemetry(Map<String, dynamic> json, String deviceId) {
    return Telemetry(
      id: json['_id'] as String?,
      deviceId: deviceId,
      timestamp: DateTime.parse(json['ts'] as String),
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 0,
      moisture: (json['moisture'] as num?)?.toDouble() ?? 0,
      lightDetected: json['light'] as bool? ?? false,
      deviceStatus: json['status'] as String? ?? 'ok',
    );
  }

  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) return 'Timeout connessione';
    if (e.type == DioExceptionType.receiveTimeout) return 'Timeout risposta server';
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final message = e.response!.data?['error'] ?? e.message;
      return 'Errore $statusCode: $message';
    }
    return 'Errore di rete: ${e.message}';
  }

  void dispose() {
    disconnectWebSocket();
    _telemetryController.close();
    _connectionStateController.close();
    _dio.close();
  }
}

// ============= Models =============

enum WebSocketState { disconnected, connecting, connected, error }

class RealtimeTelemetry {
  final String deviceId;
  final DateTime timestamp;
  final double temperature;
  final double humidity;
  final double moisture;
  final bool lightDetected;

  RealtimeTelemetry({
    required this.deviceId,
    required this.timestamp,
    required this.temperature,
    required this.humidity,
    required this.moisture,
    required this.lightDetected,
  });
}

class ApiResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ApiResult._({this.data, this.error, required this.isSuccess});

  factory ApiResult.success(T data) => ApiResult._(data: data, isSuccess: true);
  factory ApiResult.error(String error) => ApiResult._(error: error, isSuccess: false);
}