class AdminOrganizer {
  final int id;
  final String name;
  final String email;
  final String role;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminOrganizer({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminOrganizer.fromJson(Map<String, dynamic> json) {
    return AdminOrganizer(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      active: json['active'] as bool,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );
  }
}
