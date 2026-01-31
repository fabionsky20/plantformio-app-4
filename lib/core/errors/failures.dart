import 'package:equatable/equatable.dart';

/// Base failure class following functional error handling pattern
/// Used with Either<Failure, Success> pattern
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

// ============= Network Failures =============

/// Failure when there's no internet connection
class NoInternetFailure extends Failure {
  const NoInternetFailure({
    super.message = 'Nessuna connessione internet',
    super.code = 'NO_INTERNET',
  });
}

/// Failure when server returns an error
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({
    super.message = 'Errore del server',
    super.code = 'SERVER_ERROR',
    this.statusCode,
  });

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Failure when request times out
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'Richiesta scaduta',
    super.code = 'TIMEOUT',
  });
}

/// Failure when not authorized
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Accesso non autorizzato',
    super.code = 'UNAUTHORIZED',
  });
}

/// Failure when resource not found
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Risorsa non trovata',
    super.code = 'NOT_FOUND',
  });
}

// ============= BLE Failures =============

/// Failure when BLE is not available
class BleNotAvailableFailure extends Failure {
  const BleNotAvailableFailure({
    super.message = 'Bluetooth non disponibile su questo dispositivo',
    super.code = 'BLE_NOT_AVAILABLE',
  });
}

/// Failure when BLE is disabled
class BleDisabledFailure extends Failure {
  const BleDisabledFailure({
    super.message = 'Bluetooth disattivato. Attivalo per continuare.',
    super.code = 'BLE_DISABLED',
  });
}

/// Failure when BLE permission is denied
class BlePermissionDeniedFailure extends Failure {
  const BlePermissionDeniedFailure({
    super.message = 'Permesso Bluetooth negato. Concedi i permessi nelle impostazioni.',
    super.code = 'BLE_PERMISSION_DENIED',
  });
}

/// Failure when BLE scan fails
class BleScanFailure extends Failure {
  const BleScanFailure({
    super.message = 'Impossibile cercare dispositivi Bluetooth',
    super.code = 'BLE_SCAN_FAILED',
  });
}

/// Failure when BLE connection fails
class BleConnectionFailure extends Failure {
  const BleConnectionFailure({
    super.message = 'Impossibile connettersi al dispositivo',
    super.code = 'BLE_CONNECTION_FAILED',
  });
}

/// Failure when BLE device not found
class BleDeviceNotFoundFailure extends Failure {
  const BleDeviceNotFoundFailure({
    super.message = 'Dispositivo non trovato. Assicurati che sia acceso.',
    super.code = 'BLE_DEVICE_NOT_FOUND',
  });
}

/// Failure when BLE service not found
class BleServiceNotFoundFailure extends Failure {
  const BleServiceNotFoundFailure({
    super.message = 'Servizio BLE non trovato sul dispositivo',
    super.code = 'BLE_SERVICE_NOT_FOUND',
  });
}

/// Failure when BLE write fails
class BleWriteFailure extends Failure {
  const BleWriteFailure({
    super.message = 'Impossibile inviare dati al dispositivo',
    super.code = 'BLE_WRITE_FAILED',
  });
}

/// Failure when BLE operation times out
class BleTimeoutFailure extends Failure {
  const BleTimeoutFailure({
    super.message = 'Operazione Bluetooth scaduta',
    super.code = 'BLE_TIMEOUT',
  });
}

// ============= Configuration Failures =============

/// Failure when configuration is invalid
class InvalidConfigurationFailure extends Failure {
  const InvalidConfigurationFailure({
    super.message = 'Configurazione non valida',
    super.code = 'INVALID_CONFIG',
  });
}

/// Failure when device configuration fails
class DeviceConfigurationFailure extends Failure {
  const DeviceConfigurationFailure({
    super.message = 'Configurazione del dispositivo fallita',
    super.code = 'DEVICE_CONFIG_FAILED',
  });
}

// ============= Storage Failures =============

/// Failure when local storage operation fails
class StorageFailure extends Failure {
  const StorageFailure({
    super.message = 'Errore di archiviazione locale',
    super.code = 'STORAGE_ERROR',
  });
}

/// Failure when cache is invalid or expired
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Cache non valida o scaduta',
    super.code = 'CACHE_ERROR',
  });
}

// ============= Validation Failures =============

/// Failure when validation fails
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    super.message = 'Validazione fallita',
    super.code = 'VALIDATION_FAILED',
    this.fieldErrors,
  });

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

// ============= Unknown Failure =============

/// Failure for unexpected errors
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'Si è verificato un errore imprevisto',
    super.code = 'UNKNOWN_ERROR',
  });
}
