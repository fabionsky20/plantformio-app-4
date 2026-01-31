/// Custom exceptions for PlantMonitor app
library;

/// Base exception class for all app exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

// ============= Network Exceptions =============

/// Exception thrown when there's no internet connection
class NoInternetException extends AppException {
  const NoInternetException({
    super.message = 'No internet connection',
    super.code = 'NO_INTERNET',
    super.originalError,
  });
}

/// Exception thrown when a server error occurs
class ServerException extends AppException {
  final int? statusCode;

  const ServerException({
    super.message = 'Server error occurred',
    super.code = 'SERVER_ERROR',
    super.originalError,
    this.statusCode,
  });

  @override
  String toString() => 'ServerException: $message (status: $statusCode)';
}

/// Exception thrown when request times out
class TimeoutException extends AppException {
  const TimeoutException({
    super.message = 'Request timed out',
    super.code = 'TIMEOUT',
    super.originalError,
  });
}

/// Exception thrown when authentication fails
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Unauthorized access',
    super.code = 'UNAUTHORIZED',
    super.originalError,
  });
}

/// Exception thrown when resource is not found
class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'Resource not found',
    super.code = 'NOT_FOUND',
    super.originalError,
  });
}

// ============= BLE Exceptions =============

/// Exception thrown when BLE is not available
class BleNotAvailableException extends AppException {
  const BleNotAvailableException({
    super.message = 'Bluetooth is not available on this device',
    super.code = 'BLE_NOT_AVAILABLE',
    super.originalError,
  });
}

/// Exception thrown when BLE is turned off
class BleDisabledException extends AppException {
  const BleDisabledException({
    super.message = 'Bluetooth is turned off',
    super.code = 'BLE_DISABLED',
    super.originalError,
  });
}

/// Exception thrown when BLE permission is denied
class BlePermissionDeniedException extends AppException {
  const BlePermissionDeniedException({
    super.message = 'Bluetooth permission denied',
    super.code = 'BLE_PERMISSION_DENIED',
    super.originalError,
  });
}

/// Exception thrown when BLE scan fails
class BleScanException extends AppException {
  const BleScanException({
    super.message = 'Failed to scan for BLE devices',
    super.code = 'BLE_SCAN_FAILED',
    super.originalError,
  });
}

/// Exception thrown when BLE connection fails
class BleConnectionException extends AppException {
  const BleConnectionException({
    super.message = 'Failed to connect to BLE device',
    super.code = 'BLE_CONNECTION_FAILED',
    super.originalError,
  });
}

/// Exception thrown when BLE device is not found
class BleDeviceNotFoundException extends AppException {
  const BleDeviceNotFoundException({
    super.message = 'BLE device not found',
    super.code = 'BLE_DEVICE_NOT_FOUND',
    super.originalError,
  });
}

/// Exception thrown when BLE service or characteristic is not found
class BleServiceNotFoundException extends AppException {
  const BleServiceNotFoundException({
    super.message = 'BLE service or characteristic not found',
    super.code = 'BLE_SERVICE_NOT_FOUND',
    super.originalError,
  });
}

/// Exception thrown when BLE write operation fails
class BleWriteException extends AppException {
  const BleWriteException({
    super.message = 'Failed to write to BLE device',
    super.code = 'BLE_WRITE_FAILED',
    super.originalError,
  });
}

/// Exception thrown when BLE operation times out
class BleTimeoutException extends AppException {
  const BleTimeoutException({
    super.message = 'BLE operation timed out',
    super.code = 'BLE_TIMEOUT',
    super.originalError,
  });
}

// ============= Configuration Exceptions =============

/// Exception thrown when configuration is invalid
class InvalidConfigurationException extends AppException {
  const InvalidConfigurationException({
    super.message = 'Invalid configuration',
    super.code = 'INVALID_CONFIG',
    super.originalError,
  });
}

/// Exception thrown when device configuration fails
class DeviceConfigurationException extends AppException {
  const DeviceConfigurationException({
    super.message = 'Failed to configure device',
    super.code = 'DEVICE_CONFIG_FAILED',
    super.originalError,
  });
}

// ============= Storage Exceptions =============

/// Exception thrown when local storage operation fails
class StorageException extends AppException {
  const StorageException({
    super.message = 'Local storage error',
    super.code = 'STORAGE_ERROR',
    super.originalError,
  });
}

/// Exception thrown when cache is invalid or expired
class CacheException extends AppException {
  const CacheException({
    super.message = 'Cache error or expired',
    super.code = 'CACHE_ERROR',
    super.originalError,
  });
}

// ============= Validation Exceptions =============

/// Exception thrown when validation fails
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    super.message = 'Validation failed',
    super.code = 'VALIDATION_FAILED',
    super.originalError,
    this.fieldErrors,
  });
}
