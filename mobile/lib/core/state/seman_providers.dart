import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../config/backend_config.dart';
import '../models/emergency_contact.dart';
import '../models/safe_route.dart';
import '../models/safety_report.dart';
import '../models/seman_state_models.dart';
import '../services/backend_alert_client.dart';
import '../services/server_alert_service.dart';
import '../services/sms_service.dart';
import '../storage/local_database.dart';

class ConfigNotifier extends Notifier<ConfigState> {
  static const List<EmergencyContact> _defaultContacts = [
    EmergencyContact(
      id: 'contact_1',
      name: 'Mom',
      phone: '+1 (555) 914-2201',
      priorityRank: 1,
      roleLabel: 'Primary',
    ),
    EmergencyContact(
      id: 'contact_2',
      name: 'Mark (Brother)',
      phone: '+1 (555) 438-7719',
      priorityRank: 2,
      roleLabel: 'Secondary',
    ),
  ];

  @override
  ConfigState build() {
    Future.microtask(_hydrateFromLocalDb);
    return const ConfigState(
      contacts: _defaultContacts,
      sosTemplate: ConfigState.defaultSosTemplate,
      isSaving: false,
      savedRecently: false,
      hasSmsPermission: false,
    );
  }

  Future<void> _hydrateFromLocalDb() async {
    final db = LocalDatabase.instance;
    final contacts = await db.loadContacts(defaultSeed: _defaultContacts);
    final template = await db.loadSosTemplate();
    final smsGranted = await SmsService.instance.hasSmsPermission();

    state = state.copyWith(
      contacts: contacts,
      sosTemplate: template,
      hasSmsPermission: smsGranted,
      isLoaded: true,
    );
  }

  Future<bool> requestSmsPermission() async {
    final granted = await SmsService.instance.requestSmsPermission();
    state = state.copyWith(hasSmsPermission: granted);
    return granted;
  }

  void updateTemplate(String value) {
    state = state.copyWith(sosTemplate: value, savedRecently: false);
  }

  Future<void> resetTemplate() async {
    state = state.copyWith(
      sosTemplate: ConfigState.defaultSosTemplate,
      savedRecently: false,
    );
    await LocalDatabase.instance.saveSosTemplate(state.sosTemplate);
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String? roleLabel,
  }) async {
    final rank = state.contacts.length + 1;
    final defaultRole = switch (rank) {
      1 => 'Primary',
      2 => 'Secondary',
      _ => 'Guardian',
    };
    final newContact = EmergencyContact(
      id: 'contact_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      priorityRank: rank,
      roleLabel:
          (roleLabel != null && roleLabel.trim().isNotEmpty)
              ? roleLabel.trim()
              : defaultRole,
    );
    final updated = [...state.contacts, newContact];
    state = state.copyWith(contacts: updated, savedRecently: false);
    await LocalDatabase.instance.replaceAllContacts(updated);
  }

  Future<void> removeContact(String id) async {
    final remaining = state.contacts.where((c) => c.id != id).toList();
    final reindexed = <EmergencyContact>[];
    for (var i = 0; i < remaining.length; i++) {
      final rank = i + 1;
      reindexed.add(
        remaining[i].copyWith(
          priorityRank: rank,
          roleLabel: rank == 1
              ? 'Primary'
              : (rank == 2 ? 'Secondary' : remaining[i].roleLabel),
        ),
      );
    }
    state = state.copyWith(contacts: reindexed, savedRecently: false);
    await LocalDatabase.instance.replaceAllContacts(reindexed);
  }

  Future<void> saveConfiguration() async {
    state = state.copyWith(isSaving: true, savedRecently: false);
    await LocalDatabase.instance.replaceAllContacts(state.contacts);
    await LocalDatabase.instance.saveSosTemplate(state.sosTemplate);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    state = state.copyWith(isSaving: false, savedRecently: true);
  }
}

final configProvider = NotifierProvider<ConfigNotifier, ConfigState>(
  ConfigNotifier.new,
);

class ReportsNotifier extends Notifier<ReportsState> {
  @override
  ReportsState build() {
    Future.microtask(_loadLocalReports);
    return const ReportsState(
      detectedArea: '4th St & Oak Ave • Current Location',
      latitude: 9.0108,
      longitude: 38.7613,
      submittedReports: [],
    );
  }

  Future<void> _loadLocalReports() async {
    final saved = await LocalDatabase.instance.loadLocalReports();
    if (saved.isNotEmpty) {
      state = state.copyWith(submittedReports: saved);
    }
  }

  void updateDetectedArea(String areaLabel, {double? lat, double? lng}) {
    state = state.copyWith(
      detectedArea: areaLabel,
      latitude: lat ?? state.latitude,
      longitude: lng ?? state.longitude,
    );
  }

  Future<SafetyReport> submitReport({
    required SafetyStatus status,
    required List<HazardTag> hazardTags,
    required String note,
  }) async {
    final now = DateTime.now();
    final report = SafetyReport(
      id: 'rep_${now.microsecondsSinceEpoch}',
      clientReportId: 'cli_${now.microsecondsSinceEpoch}',
      areaLabel: state.detectedArea,
      latitude: state.latitude,
      longitude: state.longitude,
      status: status,
      hazardTags: List.unmodifiable(hazardTags),
      note: note.trim(),
      createdAt: now,
    );
    state = state.copyWith(
      submittedReports: [report, ...state.submittedReports],
    );
    await LocalDatabase.instance.saveLocalReport(report);
    return report;
  }
}

final reportsProvider = NotifierProvider<ReportsNotifier, ReportsState>(
  ReportsNotifier.new,
);

class MapNotifier extends Notifier<MapState> {
  static const LatLng _defaultCenter = LatLng(9.0108, 38.7613);

  static const List<SearchDestination> presetDestinations = [
    SearchDestination(
      id: 'dest_central_station',
      name: 'Central Station',
      subtitle: 'Transit Hub • Well-Lit Corridor',
      safetyPercent: 94,
      etaMinutes: 28,
      isHaven: false,
      location: LatLng(9.0168, 38.7666),
    ),
    SearchDestination(
      id: 'dest_haven_04',
      name: 'Haven 04 • Oak St Pharmacy',
      subtitle: 'Verified Safe Haven • Open 24/7',
      safetyPercent: 98,
      etaMinutes: 9,
      isHaven: true,
      location: LatLng(9.0131, 38.7629),
    ),
    SearchDestination(
      id: 'dest_north_plaza',
      name: 'Northgate Plaza',
      subtitle: 'High Foot Traffic • Patrolled Zone',
      safetyPercent: 91,
      etaMinutes: 17,
      isHaven: false,
      location: LatLng(9.0181, 38.7641),
    ),
    SearchDestination(
      id: 'dest_library_south',
      name: 'Civic Library South',
      subtitle: 'Verified Haven • Security Desk',
      safetyPercent: 96,
      etaMinutes: 14,
      isHaven: true,
      location: LatLng(9.0091, 38.7649),
    ),
  ];

  static const List<MapZone> _defaultZones = [
    MapZone(
      id: 'zone_safe_haven',
      zoneType: ZoneSafetyType.safe,
      label: 'Oak Ave Safe Hub',
      polygonPoints: [
        LatLng(9.0124, 38.7617),
        LatLng(9.0139, 38.7617),
        LatLng(9.0139, 38.7636),
        LatLng(9.0124, 38.7636),
      ],
    ),
    MapZone(
      id: 'zone_dim_alley',
      zoneType: ZoneSafetyType.danger,
      label: 'Dim Path Warning Zone',
      polygonPoints: [
        LatLng(9.0144, 38.7652),
        LatLng(9.0160, 38.7652),
        LatLng(9.0160, 38.7676),
        LatLng(9.0144, 38.7676),
      ],
    ),
  ];

  static const List<MapCorridor> _defaultCorridors = [
    MapCorridor(
      id: 'corr_well_lit_1',
      lightingStatus: CorridorLightingStatus.wellLit,
      safetyScore: 95,
      label: 'Well-Lit',
      polyline: [
        LatLng(9.0108, 38.7613),
        LatLng(9.0124, 38.7624),
        LatLng(9.0139, 38.7638),
        LatLng(9.0154, 38.7651),
      ],
    ),
    MapCorridor(
      id: 'corr_dim_1',
      lightingStatus: CorridorLightingStatus.dimPath,
      safetyScore: 42,
      label: 'Dim Path',
      warningReason: 'Low streetlamp coverage reported off-route.',
      polyline: [
        LatLng(9.0140, 38.7644),
        LatLng(9.0150, 38.7659),
        LatLng(9.0158, 38.7669),
      ],
    ),
  ];

  static const List<SafeHavenPin> _defaultHavens = [
    SafeHavenPin(
      id: 'haven_04',
      code: 'Haven 04',
      name: 'Oak St Pharmacy',
      location: LatLng(9.0131, 38.7629),
      isOpen247: true,
      verified: true,
    ),
  ];

  @override
  MapState build() {
    return MapState(
      userLocation: _defaultCenter,
      activeRoute: const SafeRouteSummary(
        routeId: 'route_central_station',
        destinationName: 'Central Station',
        safetyScorePercent: 94,
        etaMinutes: 28,
        distanceMeters: 2100,
        isLiveCorridorHealthy: true,
        polyline: [
          LatLng(9.0108, 38.7613),
          LatLng(9.0120, 38.7621),
          LatLng(9.0131, 38.7629),
          LatLng(9.0144, 38.7639),
          LatLng(9.0156, 38.7652),
          LatLng(9.0168, 38.7666),
        ],
        destination: LatLng(9.0168, 38.7666),
      ),
      zones: _defaultZones,
      corridors: _defaultCorridors,
      havens: _defaultHavens,
      preferences: const RoutePreferences(),
      is3dEnabled: true,
      showIlluminationLayer: true,
      showSafetyLayers: true,
      searchQuery: '',
      sosActive: false,
      recenterNonce: 0,
    );
  }

  /// Apply real GeoJSON/JSON map layer payload returned by `GET /map/layers`.
  void applyBackendMapLayers(Map<String, dynamic> payload) {
    final data = (payload['data'] as Map<String, dynamic>?) ?? payload;
    final zonesJson = (data['zones'] as List<dynamic>? ?? const []);
    final corridorsJson = (data['corridors'] as List<dynamic>? ?? const []);
    final havensJson = (data['havens'] as List<dynamic>? ?? const []);

    state = state.copyWith(
      zones: zonesJson
          .map((z) => MapZone.fromJson(z as Map<String, dynamic>))
          .toList(),
      corridors: corridorsJson
          .map((c) => MapCorridor.fromJson(c as Map<String, dynamic>))
          .toList(),
      havens: havensJson
          .map((h) => SafeHavenPin.fromJson(h as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Apply real route payload returned by `POST /routes/safe`.
  void applyBackendRoute(Map<String, dynamic> payload) {
    final data = (payload['data'] as Map<String, dynamic>?) ?? payload;
    state = state.copyWith(activeRoute: SafeRouteSummary.fromJson(data));
  }

  Future<void> syncUserGpsLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition();
        final nextLoc = LatLng(pos.latitude, pos.longitude);
        state = state.copyWith(
          userLocation: nextLoc,
          recenterNonce: state.recenterNonce + 1,
        );
        ref.read(reportsProvider.notifier).updateDetectedArea(
              'Current GPS (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)})',
              lat: pos.latitude,
              lng: pos.longitude,
            );
        return;
      }
    } catch (_) {
      // Fall back to current location when GPS plugin is unavailable (e.g. tests).
    }
    recenter();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectDestination(SearchDestination dest) {
    final origin = state.userLocation;
    final mid1 = LatLng(
      (origin.latitude * 2 + dest.location.latitude) / 3,
      (origin.longitude * 2 + dest.location.longitude) / 3,
    );
    final mid2 = LatLng(
      (origin.latitude + dest.location.latitude * 2) / 3,
      (origin.longitude + dest.location.longitude * 2) / 3,
    );
    state = state.copyWith(
      searchQuery: '',
      activeRoute: SafeRouteSummary(
        routeId: dest.id,
        destinationName: dest.name,
        safetyScorePercent: dest.safetyPercent,
        etaMinutes: dest.etaMinutes,
        distanceMeters: dest.etaMinutes * 75,
        isLiveCorridorHealthy: dest.safetyPercent >= 85,
        polyline: [origin, mid1, mid2, dest.location],
        destination: dest.location,
      ),
      recenterNonce: state.recenterNonce + 1,
    );
  }

  void toggle3d() {
    state = state.copyWith(is3dEnabled: !state.is3dEnabled);
  }

  void toggleIlluminationLayer() {
    state = state.copyWith(
      showIlluminationLayer: !state.showIlluminationLayer,
    );
  }

  void toggleSafetyLayers() {
    state = state.copyWith(showSafetyLayers: !state.showSafetyLayers);
  }

  void updatePreferences(RoutePreferences preferences) {
    state = state.copyWith(preferences: preferences);
  }

  void recenter() {
    state = state.copyWith(recenterNonce: state.recenterNonce + 1);
  }

  void setSosActive(bool active) {
    state = state.copyWith(sosActive: active);
  }
}

final mapProvider = NotifierProvider<MapNotifier, MapState>(
  MapNotifier.new,
);

class ServerAlertsNotifier extends Notifier<ServerAlert?> {
  @override
  ServerAlert? build() {
    ref.onDispose(() {
      BackendAlertClient.instance.stopPolling();
    });

    // Initialize plugin, load backend URL, request OS permission, and start polling.
    Future.microtask(() async {
      await BackendConfig.loadPersistedUrl();
      await ServerAlertService.instance.initialize();
      await ServerAlertService.instance.requestPermission();

      // Route notification taps to re-surface the in-app banner.
      ServerAlertService.instance.onNotificationTapped = (alertId) {
        final current = state;
        if (current != null && current.id == alertId) {
          state = current.copyWith(acknowledged: false);
        }
      };

      // Connect backend poller to trigger alerts when the backend returns them.
      BackendAlertClient.instance.startPolling(
        onAlert: (alert) => receiveServerAlert(alert),
      );
    });
    return null;
  }

  /// Call this when an alert payload arrives from the backend —
  /// either from a FCM data-message handler or an HTTP poll response.
  ///
  /// Effect 1: sets state → shows the in-app [ServerAlertBanner] overlay.
  /// Effect 2: fires a local OS notification so the user is alerted
  ///           even when the app is backgrounded or screen is off.
  Future<void> receiveServerAlert(ServerAlert alert) async {
    state = alert;
    await ServerAlertService.instance.showAlert(alert);
  }

  /// Dismiss the banner, cancel its matching OS notification, and acknowledge to backend.
  Future<void> dismissAlert() async {
    final current = state;
    if (current != null) {
      await ServerAlertService.instance.cancelAlert(current.id);
      BackendAlertClient.instance.acknowledgeAlert(current.id);
    }
    state = null;
  }

  /// Dev/test helper — fires a demo critical alert so you can verify the
  /// full notification → banner → SOS SMS flow without a live backend.
  Future<void> triggerDemoServerAlert() async {
    final mapState = ref.read(mapProvider);
    final area = ref.read(reportsProvider).detectedArea;
    final alert = ServerAlert(
      id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
      title: 'SEMAN Safety Alert',
      body:
          'High-risk corridor detected near $area. '
          'Tap "Send SOS" to alert your emergency contacts immediately.',
      severity: AlertSeverity.critical,
      areaLabel: area,
      receivedAt: DateTime.now().toUtc(),
      location: mapState.userLocation,
    );
    await receiveServerAlert(alert);
  }
}

final serverAlertsProvider =
    NotifierProvider<ServerAlertsNotifier, ServerAlert?>(
  ServerAlertsNotifier.new,
);
