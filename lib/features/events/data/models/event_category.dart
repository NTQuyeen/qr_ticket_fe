class EventCategory {
  final int id;
  final String name;
  final String? description;

  const EventCategory({required this.id, required this.name, this.description});

  factory EventCategory.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! num || name is! String || name.trim().isEmpty) {
      throw const FormatException('Dữ liệu danh mục không hợp lệ.');
    }
    return EventCategory(
      id: id.toInt(),
      name: name,
      description: json['description'] as String?,
    );
  }
}
