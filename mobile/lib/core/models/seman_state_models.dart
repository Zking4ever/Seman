import 'package:latlong2/latlong.dart' show LatLng;

import '../config/backend_config.dart';
import 'emergency_contact.dart';
import 'safe_route.dart';
import 'safety_report.dart';

class SemanApiEndpoints {
  /// Base URL configured in [BackendConfig].
  static String get baseUrl => BackendConfig.baseUrl;

  static String get mapLayers => BackendConfig.mapLayers;
  static String get safeRoutes => BackendConfig.safeRoutes;
  static String get searchPlaces => BackendConfig.searchPlaces;
  static String get reports => BackendConfig.reports;
  static String get nearbyReports => BackendConfig.nearbyReports;
  static String get reverseGeocode => BackendConfig.reverseGeocode;
  static String get alertsPoll => BackendConfig.alertsActive;
  static String get alertsAck => '${BackendConfig.baseUrl}/alerts/{id}/ack';
  static String get sosTrigger => BackendConfig.sosTrigger;
}

enum AlertSeverity {
  info('info'),
  warning('warning'),
  critical('critical');

  const AlertSeverity(this.apiValue);
  final String apiValue;

  static AlertSeverity fromApi(String? value) {
    return AlertSeverity.values.firstWhere(
      (s) => s.apiValue == value,
      orElse: () => AlertSeverity.warning,
    );
  }
}

class ServerAlert {
  const ServerAlert({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
    required this.areaLabel,
    required this.receivedAt,
    this.location,
    this.acknowledged = false,
  });

  final String id;
  final String title;
  final String body;
  final AlertSeverity severity;
  final String areaLabel;
  final DateTime receivedAt;
  final LatLng? location;
  final bool acknowledged;

  ServerAlert copyWith({bool? acknowledged}) {
    return ServerAlert(
      id: id,
      title: title,
      body: body,
      severity: severity,
      areaLabel: areaLabel,
      receivedAt: receivedAt,
      location: location,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }

  factory ServerAlert.fromJson(Map<String, dynamic> json) {
    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    return ServerAlert(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      severity: AlertSeverity.fromApi(json['severity'] as String?),
      areaLabel: (json['area_label'] as String?) ?? 'Nearby Area',
      receivedAt: json['received_at'] != null
          ? DateTime.parse(json['received_at'] as String)
          : DateTime.now().toUtc(),
      location: (lat != null && lng != null) ? LatLng(lat, lng) : null,
    );
  }
}

class ConfigState {
  const ConfigState({
    required this.contacts,
    required this.sosTemplate,
    required this.isSaving,
    required this.savedRecently,
    required this.hasSmsPermission,
    this.isLoaded = false,
  });

  static const String defaultSosTemplate =
      'EMERGENCY: I need immediate assistance! Here is my live SEMAN GPS location: {Current_Address} | Battery: {Battery_Level}';

  final List<EmergencyContact> contacts;
  final String sosTemplate;
  final bool isSaving;
  final bool savedRecently;
  final bool hasSmsPermission;
  final bool isLoaded;

  bool get isValidBeaconFormat =>
      sosTemplate.trim().isNotEmpty &&
      (sosTemplate.contains('{Current_Address}') ||
          sosTemplate.contains('{Map_Link}'));

  String renderPreview({
    String address = '4th St & Oak Ave',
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
    bool? isSaving,
    bool? savedRecently,
    bool? hasSmsPermission,
    bool? isLoaded,
  }) {
    return ConfigState(
      contacts: contacts ?? this.contacts,
      sosTemplate: sosTemplate ?? this.sosTemplate,
      isSaving: isSaving ?? this.isSaving,
      savedRecently: savedRecently ?? this.savedRecently,
      hasSmsPermission: hasSmsPermission ?? this.hasSmsPermission,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class MapState {
  const MapState({
    required this.userLocation,
    required this.activeRoute,
    required this.zones,
    required this.corridors,
    required this.havens,
    required this.preferences,
    required this.is3dEnabled,
    required this.showIlluminationLayer,
    required this.showSafetyLayers,
    required this.searchQuery,
    required this.sosActive,
    required this.recenterNonce,
  });

  final LatLng userLocation;
  final SafeRouteSummary activeRoute;
  final List<MapZone> zones;
  final List<MapCorridor> corridors;
  final List<SafeHavenPin> havens;
  final RoutePreferences preferences;
  final bool is3dEnabled;
  final bool showIlluminationLayer;
  final bool showSafetyLayers;
  final String searchQuery;
  final bool sosActive;
  final int recenterNonce;

  MapState copyWith({
    LatLng? userLocation,
    SafeRouteSummary? activeRoute,
    List<MapZone>? zones,
    List<MapCorridor>? corridors,
    List<SafeHavenPin>? havens,
    RoutePreferences? preferences,
    bool? is3dEnabled,
    bool? showIlluminationLayer,
    bool? showSafetyLayers,
    String? searchQuery,
    bool? sosActive,
    int? recenterNonce,
  }) {
    return MapState(
      userLocation: userLocation ?? this.userLocation,
      activeRoute: activeRoute ?? this.activeRoute,
      zones: zones ?? this.zones,
      corridors: corridors ?? this.corridors,
      havens: havens ?? this.havens,
      preferences: preferences ?? this.preferences,
      is3dEnabled: is3dEnabled ?? this.is3dEnabled,
      showIlluminationLayer:
          showIlluminationLayer ?? this.showIlluminationLayer,
      showSafetyLayers: showSafetyLayers ?? this.showSafetyLayers,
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
