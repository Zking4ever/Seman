import 'emergency_contact.dart';
import 'safe_route.dart';
import 'safety_report.dart';

class SemanApiEndpoints {
  /// Configure this base URL when integrating with your SEMAN backend.
  static const String baseUrl = 'https://api.seman.app/api/v1';

  static const String mapLayers = '/map/layers';
  static const String safeRoutes = '/routes/safe';
  static const String searchPlaces = '/places/search';
  static const String reports = '/reports';
  static const String nearbyReports = '/reports/nearby';
  static const String reverseGeocode = '/geocoding/reverse';
  static const String config = '/config';
  static const String sosTemplate = '/config/sos-template';
  static const String contacts = '/contacts';
  static const String sosTrigger = '/sos/trigger';
}

class ConfigState {
  const ConfigState({
    required this.contacts,
    required this.sosTemplate,
    required this.activeShield,
    required this.isSaving,
    required this.savedRecently,
  });

  static const String defaultSosTemplate =
      'EMERGENCY: I need immediate assistance! Here is my live SEMAN GPS location: {Current_Address} | Battery: {Battery_Level}';

  final List<EmergencyContact> contacts;
  final String sosTemplate;
  final bool activeShield;
  final bool isSaving;
  final bool savedRecently;

  bool get isValidBeaconFormat =>
      sosTemplate.trim().isNotEmpty &&
      (sosTemplate.contains('{Current_Address}') ||
          sosTemplate.contains('{Map_Link}'));

  String renderPreview({
    String address = '742 Evergreen Terrace, Springfield',
    String battery = '84%',
    String mapLink = 'https://seman.live/loc/8492',
  }) {
    return sosTemplate
        .replaceAll('{Current_Address}', address)
        .replaceAll('{Battery_Level}', battery)
        .replaceAll('{Map_Link}', mapLink);
  }

  ConfigState copyWith({
    List<EmergencyContact>? contacts,
    String? sosTemplate,
    bool? activeShield,
    bool? isSaving,
    bool? savedRecently,
  }) {
    return ConfigState(
      contacts: contacts ?? this.contacts,
      sosTemplate: sosTemplate ?? this.sosTemplate,
      activeShield: activeShield ?? this.activeShield,
      isSaving: isSaving ?? this.isSaving,
      savedRecently: savedRecently ?? this.savedRecently,
    );
  }
}

class MapState {
  const MapState({
    required this.activeRoute,
    required this.preferences,
    required this.is3dEnabled,
    required this.showIlluminationLayer,
    required this.showStreetTilesLayer,
    required this.showSafetyBadges,
    required this.searchQuery,
    required this.sosActive,
    required this.recenterNonce,
  });

  final SafeRouteSummary activeRoute;
  final RoutePreferences preferences;
  final bool is3dEnabled;
  final bool showIlluminationLayer;
  final bool showStreetTilesLayer;
  final bool showSafetyBadges;
  final String searchQuery;
  final bool sosActive;
  final int recenterNonce;

  MapState copyWith({
    SafeRouteSummary? activeRoute,
    RoutePreferences? preferences,
    bool? is3dEnabled,
    bool? showIlluminationLayer,
    bool? showStreetTilesLayer,
    bool? showSafetyBadges,
    String? searchQuery,
    bool? sosActive,
    int? recenterNonce,
  }) {
    return MapState(
      activeRoute: activeRoute ?? this.activeRoute,
      preferences: preferences ?? this.preferences,
      is3dEnabled: is3dEnabled ?? this.is3dEnabled,
      showIlluminationLayer:
          showIlluminationLayer ?? this.showIlluminationLayer,
      showStreetTilesLayer: showStreetTilesLayer ?? this.showStreetTilesLayer,
      showSafetyBadges: showSafetyBadges ?? this.showSafetyBadges,
      searchQuery: searchQuery ?? this.searchQuery,
      sosActive: sosActive ?? this.sosActive,
      recenterNonce: recenterNonce ?? this.recenterNonce,
    );
  }
}

class ReportsState {
  const ReportsState({
    required this.detectedArea,
    required this.latitude,
    required this.longitude,
    required this.submittedReports,
  });

  final String detectedArea;
  final double latitude;
  final double longitude;
  final List<SafetyReport> submittedReports;

  ReportsState copyWith({
    String? detectedArea,
    double? latitude,
    double? longitude,
    List<SafetyReport>? submittedReports,
  }) {
    return ReportsState(
      detectedArea: detectedArea ?? this.detectedArea,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      submittedReports: submittedReports ?? this.submittedReports,
    );
  }
}
