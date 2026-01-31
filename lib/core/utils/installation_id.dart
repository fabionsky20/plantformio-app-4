import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';

/// Manages the unique installation ID for the app instance
/// This ID is used to associate devices with this specific app installation
class InstallationId {
  InstallationId._();

  static String? _cachedId;
  static const _uuid = Uuid();

  /// Gets the installation ID, creating one if it doesn't exist
  /// 
  /// The ID is persisted in SharedPreferences and remains constant
  /// for the lifetime of the app installation.
  static Future<String> getId() async {
    // Return cached ID if available
    if (_cachedId != null) {
      return _cachedId!;
    }

    final prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString(AppConstants.installationIdKey);

    if (id == null || id.isEmpty) {
      // Generate new UUID v4
      id = _uuid.v4();
      await prefs.setString(AppConstants.installationIdKey, id);
    }

    _cachedId = id;
    return id;
  }

  /// Resets the installation ID (useful for debugging or account reset)
  /// 
  /// WARNING: This will disassociate all devices from this installation!
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.installationIdKey);
    _cachedId = null;
  }

  /// Checks if an installation ID exists
  static Future<bool> exists() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(AppConstants.installationIdKey);
    return id != null && id.isNotEmpty;
  }

  /// Gets the installation ID synchronously (only if cached)
  /// Returns null if not yet loaded
  static String? getCachedId() => _cachedId;

  /// Preloads the installation ID into cache
  static Future<void> preload() async {
    await getId();
  }
}
