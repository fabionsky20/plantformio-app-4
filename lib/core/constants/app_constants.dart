/// General application constants
library;

class AppConstants {
  AppConstants._();

  /// Application name
  static const String appName = 'PlantMonitor';
  
  /// Application version
  static const String appVersion = '1.0.0';
  
  // ============= Storage Keys =============
  
  /// Key for storing installation ID
  static const String installationIdKey = 'installation_id';
  
  /// Key for storing FCM token
  static const String fcmTokenKey = 'fcm_token';
  
  /// Key for storing device list cache
  static const String devicesCacheKey = 'devices_cache';
  
  /// Key for storing plant types cache
  static const String plantTypesCacheKey = 'plant_types_cache';
  
  /// Key for storing first launch flag
  static const String firstLaunchKey = 'first_launch';
  
  /// Key for storing notification settings
  static const String notificationSettingsKey = 'notification_settings';
  
  // ============= Hive Boxes =============
  
  /// Hive box for devices
  static const String devicesBox = 'devices_box';
  
  /// Hive box for telemetry cache
  static const String telemetryBox = 'telemetry_box';
  
  /// Hive box for alerts
  static const String alertsBox = 'alerts_box';
  
  /// Hive box for plant types
  static const String plantTypesBox = 'plant_types_box';
  
  // ============= Durations =============
  
  /// Telemetry refresh interval in seconds
  static const int telemetryRefreshIntervalSeconds = 30;
  
  /// Device status poll interval in seconds
  static const int deviceStatusPollIntervalSeconds = 60;
  
  /// Cache validity duration in minutes
  static const int cacheValidityMinutes = 5;
  
  /// Animation duration in milliseconds
  static const int animationDurationMs = 300;
  
  /// Splash screen duration in milliseconds
  static const int splashDurationMs = 2000;
  
  // ============= Limits =============
  
  /// Maximum number of devices per installation
  static const int maxDevicesPerInstallation = 10;
  
  /// Maximum telemetry history points to display in chart
  static const int maxTelemetryChartPoints = 24;
  
  /// Maximum alerts to keep locally
  static const int maxLocalAlerts = 100;
  
  // ============= Thresholds =============
  
  /// Temperature warning offset (degrees from ideal range)
  static const double tempWarningOffset = 2.0;
  
  /// Temperature critical offset (degrees from ideal range)
  static const double tempCriticalOffset = 5.0;
  
  /// Moisture warning offset (percentage below minimum)
  static const double moistureWarningOffset = 5.0;
  
  /// Moisture critical offset (percentage below minimum)
  static const double moistureCriticalOffset = 15.0;
  
  /// Device offline threshold in minutes
  static const int deviceOfflineThresholdMinutes = 15;
}

/// Alert type identifiers
class AlertTypes {
  AlertTypes._();

  static const String tempLow = 'temp_low';
  static const String tempHigh = 'temp_high';
  static const String tempCriticalLow = 'temp_critical_low';
  static const String tempCriticalHigh = 'temp_critical_high';
  static const String moistureLow = 'moisture_low';
  static const String moistureCritical = 'moisture_critical';
  static const String humidityLow = 'humidity_low';
  static const String humidityHigh = 'humidity_high';
  static const String deviceOffline = 'device_offline';
  static const String deviceOnline = 'device_online';
}

/// Device status identifiers
class DeviceStatus {
  DeviceStatus._();

  static const String online = 'online';
  static const String offline = 'offline';
  static const String configuring = 'configuring';
  static const String error = 'error';
}

/// Plant health status identifiers
class PlantHealthStatus {
  PlantHealthStatus._();

  static const String excellent = 'excellent';
  static const String good = 'good';
  static const String warning = 'warning';
  static const String critical = 'critical';
  static const String unknown = 'unknown';
}
