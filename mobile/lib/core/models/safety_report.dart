enum SafetyStatus {
  safe('safe', 'Safe', 'Marked as Safe'),
  caution('caution', 'Caution', 'Marked as Caution'),
  unsafe('unsafe', 'Unsafe', 'Marked as Unsafe');

  const SafetyStatus(this.apiValue, this.label, this.hintLabel);

  final String apiValue;
  final String label;
  final String hintLabel;
}

enum HazardTag {
  poorLighting('poor_lighting', 'Poor Lighting'),
  isolatedArea('isolated_area', 'Isolated Area'),
  suspiciousActivity('suspicious_activity', 'Suspicious Activity'),
  roadHazard('road_hazard', 'Road Hazard'),
  highFootTraffic('high_foot_traffic', 'High Foot Traffic');

  const HazardTag(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

class SafetyReport {
  const SafetyReport({
    required this.id,
    required this.clientReportId,
    required this.areaLabel,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.hazardTags,
    required this.note,
    required this.createdAt,
    this.synced = false,
  });

  final String id;
  final String clientReportId;
  final String areaLabel;
  final double latitude;
  final double longitude;
  final SafetyStatus status;
  final List<HazardTag> hazardTags;
  final String note;
  final DateTime createdAt;
  final bool synced;

  Map<String, dynamic> toJson() {
    return {
      'client_report_id': clientReportId,
      'area_label': areaLabel,
      'latitude': latitude,
      'longitude': longitude,
      'status': status.apiValue,
      'hazard_tags': hazardTags.map((t) => t.apiValue).toList(),
      'note': note,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}
