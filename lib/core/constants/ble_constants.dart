/// BLE Constants for PlantMonitor ESP32 devices
/// 
/// These UUIDs match the Nordic UART Service (NUS) implementation
/// in the ESP32 firmware (bluetooth_hal.cpp)
library;

class BleConstants {
  BleConstants._();

  /// Nordic UART Service UUID
  static const String serviceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  
  /// RX Characteristic UUID (Write to ESP32)
  static const String rxCharacteristicUuid = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';
  
  /// TX Characteristic UUID (Notify from ESP32)
  static const String txCharacteristicUuid = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';
  
  /// Device name prefix for scanning
  static const String deviceNamePrefix = 'PlantMonitor';
  
  /// Scan timeout in seconds
  static const int scanTimeoutSeconds = 15;
  
  /// Connection timeout in seconds
  static const int connectionTimeoutSeconds = 30;
  
  /// Write timeout in milliseconds
  static const int writeTimeoutMs = 5000;
  
  /// Maximum retries for BLE operations
  static const int maxRetries = 3;
  
  /// Delay between retries in milliseconds
  static const int retryDelayMs = 500;
}

/// Parameter indices in the BLE configuration array
/// Format: ["ssid", "password", param0, param1, ...]
class BleConfigParamIndex {
  BleConfigParamIndex._();

  static const int plantTypeId = 0;
  static const int tempMin = 1;
  static const int tempMax = 2;
  static const int humidityMin = 3;
  static const int humidityMax = 4;
  static const int moistureMin = 5;
  static const int moistureMax = 6;
  static const int lightHoursMin = 7;
  static const int deviceId = 8;
  
  /// Total number of parameters (excluding ssid and password)
  static const int totalParams = 9;
}
