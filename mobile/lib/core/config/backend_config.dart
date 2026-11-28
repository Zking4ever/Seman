import '../storage/local_database.dart';

/// Centralized configuration for the SEMAN backend server.
///
/// You can customize [defaultBaseUrl] here, or change the URL at runtime
/// directly inside the app's Config screen. The setting is persisted across
/// app restarts in the local SQLite database.
class BackendConfig {
  /// Default base URL for your SEMAN backend API.
  /// Common setups:
  /// - Android Emulator connecting to local PC: 'http://10.0.2.2:8000/api/v1'
  /// - Physical device on local Wi-Fi: 'http://192.168.1.X:8000/api/v1'
  /// - Production / Hosted server: 'https://api.seman.app/api/v1'
  static const String defaultBaseUrl = 'https://api.seman.app/api/v1';

  static String _baseUrl = defaultBaseUrl;

  /// Active base URL. Trims trailing slashes automatically.
  static String get baseUrl => _baseUrl;

  static set baseUrl(String value) {
    final clean = value.trim().replaceAll(RegExp(r'/+$'), '');
    _baseUrl = clean.isEmpty ? defaultBaseUrl : clean;
  }

  // ── Endpoints ─────────────────────────────────────────────────────────────
  static String get mapLayers => '$_baseUrl/map/layers';
  static String get safeRoutes => '$_baseUrl/routes/safe';
  static String get searchPlaces => '$_baseUrl/places/search';
  static String get reports => '$_baseUrl/reports';
  static String get nearbyReports => '$_baseUrl/reports/nearby';
  static String get reverseGeocode => '$_baseUrl/geocoding/reverse';
  static String get alertsActive => '$_baseUrl/alerts/active';
  static String alertAck(String id) => '$_baseUrl/alerts/$id/ack';
  static String get sosTrigger => '$_baseUrl/sos/trigger';

  /// Load persisted backend URL from SQLite database.
  static Future<void> loadPersistedUrl() async {
    final saved = await LocalDatabase.instance.loadBackendUrl(
      defaultUrl: defaultBaseUrl,
    );
    baseUrl = saved;
  }

  /// Update and persist a new backend URL.
  static Future<void> updateBaseUrl(String newUrl) async {
    baseUrl = newUrl;
    await LocalDatabase.instance.saveBackendUrl(_baseUrl);
  }
}
