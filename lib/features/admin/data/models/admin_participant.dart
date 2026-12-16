class AdminParticipant {
  final int id;
  final String name;
  final String email;
  final String role;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminParticipant({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminParticipant.fromJson(Map<String, dynamic> json) {
    return AdminParticipant(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'PARTICIPANT',
      active: json['active'] as bool? ?? false,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'].toString()),
    );
  }
}
