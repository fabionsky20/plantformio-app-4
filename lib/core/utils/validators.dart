/// Input validators for PlantMonitor app
library;

class Validators {
  Validators._();

  /// Validates WiFi SSID
  /// - Must not be empty
  /// - Must be between 1 and 32 characters
  /// - Must not contain certain special characters
  static String? validateSsid(String? value) {
    if (value == null || value.isEmpty) {
      return 'Inserisci il nome della rete WiFi';
    }
    
    if (value.length > 32) {
      return 'Il nome della rete non può superare 32 caratteri';
    }
    
    // Check for invalid characters (quotes would break BLE protocol)
    if (value.contains('"') || value.contains('\\')) {
      return 'Il nome della rete contiene caratteri non validi';
    }
    
    return null;
  }

  /// Validates WiFi password
  /// - Can be empty (open network)
  /// - If not empty, must be between 8 and 63 characters (WPA requirement)
  /// - Must not contain certain special characters
  static String? validateWifiPassword(String? value) {
    if (value == null || value.isEmpty) {
      // Empty password is allowed (open networks)
      return null;
    }
    
    if (value.length < 8) {
      return 'La password deve essere di almeno 8 caratteri';
    }
    
    if (value.length > 63) {
      return 'La password non può superare 63 caratteri';
    }
    
    // Check for invalid characters (quotes would break BLE protocol)
    if (value.contains('"') || value.contains('\\')) {
      return 'La password contiene caratteri non validi';
    }
    
    return null;
  }

  /// Validates device name
  /// - Must not be empty
  /// - Must be between 1 and 50 characters
  static String? validateDeviceName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Inserisci un nome per il dispositivo';
    }
    
    if (value.length > 50) {
      return 'Il nome non può superare 50 caratteri';
    }
    
    return null;
  }

  /// Validates temperature value
  /// - Must be a valid number
  /// - Must be within reasonable range (-40 to 80 °C)
  static String? validateTemperature(String? value, {bool isMin = false}) {
    if (value == null || value.isEmpty) {
      return 'Inserisci la temperatura';
    }
    
    final temp = double.tryParse(value);
    if (temp == null) {
      return 'Inserisci un valore numerico valido';
    }
    
    if (temp < -40 || temp > 80) {
      return 'La temperatura deve essere tra -40°C e 80°C';
    }
    
    return null;
  }

  /// Validates humidity/moisture percentage
  /// - Must be a valid number
  /// - Must be between 0 and 100
  static String? validatePercentage(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Inserisci $fieldName';
    }
    
    final percent = double.tryParse(value);
    if (percent == null) {
      return 'Inserisci un valore numerico valido';
    }
    
    if (percent < 0 || percent > 100) {
      return 'Il valore deve essere tra 0% e 100%';
    }
    
    return null;
  }

  /// Validates light hours
  /// - Must be a valid number
  /// - Must be between 0 and 24
  static String? validateLightHours(String? value) {
    if (value == null || value.isEmpty) {
      return 'Inserisci le ore di luce';
    }
    
    final hours = double.tryParse(value);
    if (hours == null) {
      return 'Inserisci un valore numerico valido';
    }
    
    if (hours < 0 || hours > 24) {
      return 'Le ore devono essere tra 0 e 24';
    }
    
    return null;
  }

  /// Validates that min value is less than max value
  static String? validateMinMax(double? min, double? max, String fieldName) {
    if (min == null || max == null) {
      return null; // Individual validation will catch null values
    }
    
    if (min >= max) {
      return 'Il valore minimo deve essere inferiore al massimo';
    }
    
    return null;
  }

  /// Validates email format (for future use)
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Inserisci un\'email';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Inserisci un\'email valida';
    }
    
    return null;
  }
}

/// Extension for sanitizing strings before BLE transmission
extension StringSanitization on String {
  /// Escapes special characters for BLE protocol
  /// Handles quotes and backslashes
  String get sanitizedForBle {
    return replaceAll('\\', '\\\\').replaceAll('"', '\\"');
  }
  
  /// Removes any dangerous characters
  String get cleanForBle {
    return replaceAll('"', '').replaceAll('\\', '');
  }
}
