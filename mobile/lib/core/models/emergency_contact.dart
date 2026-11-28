class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.priorityRank,
    required this.roleLabel,
  });

  final String id;
  final String name;
  final String phone;
  final int priorityRank;
  final String roleLabel;

  String get rankBadge {
    return switch (priorityRank) {
      1 => '1st',
      2 => '2nd',
      3 => '3rd',
      _ => '${priorityRank}th',
    };
  }

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    int? priorityRank,
    String? roleLabel,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      priorityRank: priorityRank ?? this.priorityRank,
      roleLabel: roleLabel ?? this.roleLabel,
    );
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      priorityRank: (json['priority_rank'] as num).toInt(),
      roleLabel: (json['role_label'] as String?) ?? 'Contact',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'priority_rank': priorityRank,
      'role_label': roleLabel,
    };
  }
}
