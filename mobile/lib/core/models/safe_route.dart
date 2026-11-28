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
  });

  final String routeId;
  final String destinationName;
  final int safetyScorePercent;
  final int etaMinutes;
  final int distanceMeters;
  final bool isLiveCorridorHealthy;

  String get title => 'To $destinationName';
  String get subtitle => '$safetyScorePercent% Safe Corridor • $etaMinutes min';
}

class SearchDestination {
  const SearchDestination({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.safetyPercent,
    required this.etaMinutes,
    required this.isHaven,
  });

  final String id;
  final String name;
  final String subtitle;
  final int safetyPercent;
  final int etaMinutes;
  final bool isHaven;
}
