import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/emergency_contact.dart';
import '../models/safe_route.dart';
import '../models/safety_report.dart';
import '../models/seman_state_models.dart';

class ConfigNotifier extends Notifier<ConfigState> {
  @override
  ConfigState build() {
    return const ConfigState(
      contacts: [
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
      ],
      sosTemplate: ConfigState.defaultSosTemplate,
      activeShield: true,
      isSaving: false,
      savedRecently: false,
    );
  }

  void updateTemplate(String value) {
    state = state.copyWith(sosTemplate: value, savedRecently: false);
  }

  void resetTemplate() {
    state = state.copyWith(
      sosTemplate: ConfigState.defaultSosTemplate,
      savedRecently: false,
    );
  }

  void addContact({
    required String name,
    required String phone,
    String? roleLabel,
  }) {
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
    state = state.copyWith(
      contacts: [...state.contacts, newContact],
      savedRecently: false,
    );
  }

  void removeContact(String id) {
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
  }

  Future<void> saveConfiguration() async {
    state = state.copyWith(isSaving: true, savedRecently: false);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    state = state.copyWith(isSaving: false, savedRecently: true);
  }

  void clearSavedFlag() {
    if (state.savedRecently) {
      state = state.copyWith(savedRecently: false);
    }
  }
}

final configProvider = NotifierProvider<ConfigNotifier, ConfigState>(
  ConfigNotifier.new,
);

class ReportsNotifier extends Notifier<ReportsState> {
  @override
  ReportsState build() {
    return const ReportsState(
      detectedArea: '4th St & Oak Ave • Current Location',
      latitude: 9.0108,
      longitude: 38.7613,
      submittedReports: [],
    );
  }

  void updateDetectedArea(String areaLabel, {double? lat, double? lng}) {
    state = state.copyWith(
      detectedArea: areaLabel,
      latitude: lat ?? state.latitude,
      longitude: lng ?? state.longitude,
    );
  }

  SafetyReport submitReport({
    required SafetyStatus status,
    required List<HazardTag> hazardTags,
    required String note,
  }) {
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
    return report;
  }
}

final reportsProvider = NotifierProvider<ReportsNotifier, ReportsState>(
  ReportsNotifier.new,
);

class MapNotifier extends Notifier<MapState> {
  static const List<SearchDestination> presetDestinations = [
    SearchDestination(
      id: 'dest_central_station',
      name: 'Central Station',
      subtitle: 'Transit Hub • Well-Lit Corridor',
      safetyPercent: 94,
      etaMinutes: 28,
      isHaven: false,
    ),
    SearchDestination(
      id: 'dest_haven_04',
      name: 'Haven 04 • Oak St Pharmacy',
      subtitle: 'Verified Safe Haven • Open 24/7',
      safetyPercent: 98,
      etaMinutes: 9,
      isHaven: true,
    ),
    SearchDestination(
      id: 'dest_north_plaza',
      name: 'Northgate Plaza',
      subtitle: 'High Foot Traffic • Patrolled Zone',
      safetyPercent: 91,
      etaMinutes: 17,
      isHaven: false,
    ),
    SearchDestination(
      id: 'dest_library_south',
      name: 'Civic Library South',
      subtitle: 'Verified Haven • Security Desk',
      safetyPercent: 96,
      etaMinutes: 14,
      isHaven: true,
    ),
  ];

  @override
  MapState build() {
    return const MapState(
      activeRoute: SafeRouteSummary(
        routeId: 'route_central_station',
        destinationName: 'Central Station',
        safetyScorePercent: 94,
        etaMinutes: 28,
        distanceMeters: 2100,
        isLiveCorridorHealthy: true,
      ),
      preferences: RoutePreferences(),
      is3dEnabled: true,
      showIlluminationLayer: true,
      showStreetTilesLayer: false,
      showSafetyBadges: true,
      searchQuery: '',
      sosActive: false,
      recenterNonce: 0,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectDestination(SearchDestination dest) {
    state = state.copyWith(
      searchQuery: '',
      activeRoute: SafeRouteSummary(
        routeId: dest.id,
        destinationName: dest.name,
        safetyScorePercent: dest.safetyPercent,
        etaMinutes: dest.etaMinutes,
        distanceMeters: dest.etaMinutes * 75,
        isLiveCorridorHealthy: dest.safetyPercent >= 85,
      ),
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

  void toggleStreetTilesLayer() {
    state = state.copyWith(
      showStreetTilesLayer: !state.showStreetTilesLayer,
    );
  }

  void toggleSafetyBadges() {
    state = state.copyWith(showSafetyBadges: !state.showSafetyBadges);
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
