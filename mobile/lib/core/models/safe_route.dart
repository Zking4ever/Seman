import 'package:latlong2/latlong.dart' show LatLng;

enum ZoneSafetyType {
  safe('safe'),
  caution('caution'),
  danger('danger');

  const ZoneSafetyType(this.apiValue);
  final String apiValue;

  static ZoneSafetyType fromApi(String? value) {
    return ZoneSafetyType.values.firstWhere(
      (z) => z.apiValue == value,
      orElse: () => ZoneSafetyType.caution,
    );
  }
}

enum CorridorLightingStatus {
  wellLit('well_lit'),
  dimPath('dim_path');

  const CorridorLightingStatus(this.apiValue);
  final String apiValue;

  static CorridorLightingStatus fromApi(String? value) {
    return CorridorLightingStatus.values.firstWhere(
      (c) => c.apiValue == value,
      orElse: () => CorridorLightingStatus.wellLit,
    );
  }
}

class MapZone {
  const MapZone({
    required this.id,
    required this.zoneType,
    required this.label,
    required this.polygonPoints,
  });

  final String id;
  final ZoneSafetyType zoneType;
  final String label;
  final List<LatLng> polygonPoints;

  factory MapZone.fromJson(Map<String, dynamic> json) {
    final rawCoords = (json['coordinates'] as List<dynamic>? ?? const []);
    final points = rawCoords
        .map(
          (c) => LatLng(
            ((c as Map<String, dynamic>)['lat'] as num).toDouble(),
            (c['lng'] as num).toDouble(),
          ),
        )
        .toList();

    return MapZone(
      id: json['id'] as String,
      zoneType: ZoneSafetyType.fromApi(json['zone_type'] as String?),
      label: (json['label'] as String?) ?? '',
      polygonPoints: points,
    );
  }
}

class MapCorridor {
  const MapCorridor({
    required this.id,
    required this.lightingStatus,
    required this.safetyScore,
    required this.label,
    required this.polyline,
    this.warningReason,
  });

  final String id;
  final CorridorLightingStatus lightingStatus;
  final int safetyScore;
  final String label;
  final List<LatLng> polyline;
  final String? warningReason;

  factory MapCorridor.fromJson(Map<String, dynamic> json) {
    final rawPts = (json['polyline'] as List<dynamic>? ?? const []);
    final points = rawPts
        .map(
          (p) => LatLng(
            ((p as Map<String, dynamic>)['lat'] as num).toDouble(),
            (p['lng'] as num).toDouble(),
          ),
        )
        .toList();

    return MapCorridor(
      id: json['id'] as String,
      lightingStatus:
          CorridorLightingStatus.fromApi(json['lighting_status'] as String?),
      safetyScore: (json['safety_score'] as num?)?.toInt() ?? 80,
      label: (json['label'] as String?) ?? '',
      polyline: points,
      warningReason: json['warning_reason'] as String?,
    );
  }
}

class SafeHavenPin {
  const SafeHavenPin({
    required this.id,
    required this.code,
    required this.name,
    required this.location,
    required this.isOpen247,
    required this.verified,
  });

  final String id;
  final String code;
  final String name;
  final LatLng location;
  final bool isOpen247;
  final bool verified;

  factory SafeHavenPin.fromJson(Map<String, dynamic> json) {
    return SafeHavenPin(
      id: json['id'] as String,
      code: (json['code'] as String?) ?? 'Haven',
      name: (json['name'] as String?) ?? 'Safe Haven',
      location: LatLng(
        (json['latitude'] as num).toDouble(),
        (json['longitude'] as num).toDouble(),
      ),
      isOpen247: (json['is_open_24_7'] as bool?) ?? true,
      verified: (json['verified'] as bool?) ?? true,
    );
  }
}

class RoutePreferences {
  const RoutePreferences({
    this.preferWellLit = true,
    this.avoidDimCorridors = true,
    this.includeVerifiedHavens = true,
    this.shareLiveTelemetry = false,
  });

  final bool preferWellLit;
  final bool avoidDimCorridors;
  final bool includeVerifiedHavens;
  final bool shareLiveTelemetry;

  RoutePreferences copyWith({
    bool? preferWellLit,
    bool? avoidDimCorridors,
    bool? includeVerifiedHavens,
    bool? shareLiveTelemetry,
  }) {
    return RoutePreferences(
      preferWellLit: preferWellLit ?? this.preferWellLit,
      avoidDimCorridors: avoidDimCorridors ?? this.avoidDimCorridors,
      includeVerifiedHavens:
          includeVerifiedHavens ?? this.includeVerifiedHavens,
      shareLiveTelemetry: shareLiveTelemetry ?? this.shareLiveTelemetry,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prefer_well_lit': preferWellLit,
      'avoid_dim_corridors': avoidDimCorridors,
      'include_verified_havens': includeVerifiedHavens,
      'share_live_telemetry': shareLiveTelemetry,
    };
  }
}

class SafeRouteSummary {
  const SafeRouteSummary({
    required this.routeId,
    required this.destinationName,
    required this.safetyScorePercent,
    required this.etaMinutes,
    required this.distanceMeters,
    required this.isLiveCorridorHealthy,
    required this.polyline,
    required this.destination,
  });

  final String routeId;
  final String destinationName;
  final int safetyScorePercent;
  final int etaMinutes;
  final int distanceMeters;
  final bool isLiveCorridorHealthy;
  final List<LatLng> polyline;
  final LatLng destination;

  String get title => 'To $destinationName';
  String get subtitle => '$safetyScorePercent% Safe Corridor • $etaMinutes min';

  factory SafeRouteSummary.fromJson(Map<String, dynamic> json) {
    final rawPts = (json['polyline'] as List<dynamic>? ?? const []);
    final pts = rawPts
        .map(
          (p) => LatLng(
            ((p as Map<String, dynamic>)['lat'] as num).toDouble(),
            (p['lng'] as num).toDouble(),
          ),
        )
        .toList();

    return SafeRouteSummary(
      routeId: json['route_id'] as String,
      destinationName: json['destination_name'] as String,
      safetyScorePercent: (json['safety_score_percent'] as num).toInt(),
      etaMinutes: (json['eta_minutes'] as num).toInt(),
      distanceMeters: (json['distance_meters'] as num).toInt(),
      isLiveCorridorHealthy: (json['is_live_corridor_healthy'] as bool?) ?? true,
      polyline: pts,
      destination: pts.isNotEmpty ? pts.last : const LatLng(9.0155, 38.7658),
    );
  }
}

class SearchDestination {
  const SearchDestination({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.safetyPercent,
    required this.etaMinutes,
    required this.isHaven,
    required this.location,
  });

  final String id;
  final String name;
  final String subtitle;
  final int safetyPercent;
  final int etaMinutes;
  final bool isHaven;
  final LatLng location;
}
