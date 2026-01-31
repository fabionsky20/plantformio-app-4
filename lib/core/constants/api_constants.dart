/// API configuration constants
///
/// Configure these values for your Oracle VM backend
class ApiConstants {
  ApiConstants._();

  // ============= Server Configuration =============

  /// Oracle VM IP address
  /// TODO: Replace with your Oracle VM public IP
  static const String serverHost = '84.8.255.56';

  /// Server port
  static const int serverPort = 3000;

  /// Base URL for HTTP requests
  static const String baseUrl = 'http://$serverHost:$serverPort';

  /// WebSocket URL for realtime updates
  static const String wsUrl = 'ws://$serverHost:$serverPort';

  // ============= Endpoints =============

  /// Devices endpoint
  static const String devicesEndpoint = '/devices';

  /// Get device by ID
  static String deviceEndpoint(String deviceId) => '/devices/$deviceId';

  /// Get telemetry history
  static String historyEndpoint(String deviceId) => '/devices/$deviceId/history';

  /// Get latest telemetry
  static String latestEndpoint(String deviceId) => '/devices/$deviceId/latest';

  // ============= Timeouts =============

  /// Connection timeout in seconds
  static const int connectionTimeoutSeconds = 10;

  /// Receive timeout in seconds
  static const int receiveTimeoutSeconds = 30;

  /// WebSocket reconnect delay in seconds
  static const int wsReconnectDelaySeconds = 5;

  /// WebSocket ping interval in seconds
  static const int wsPingIntervalSeconds = 30;

  // ============= Cache =============

  /// Telemetry cache validity in minutes
  static const int telemetryCacheMinutes = 5;

  /// Device list cache validity in minutes
  static const int deviceCacheMinutes = 10;
}
