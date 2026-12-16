class Event {
  final int id;
  final int? organizerId;
  final String? organizerName;
  final int? categoryId;
  final String? categoryName;
  final String title;
  final String? description;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String? imageUrl;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Event({
    required this.id,
    this.organizerId,
    this.organizerName,
    this.categoryId,
    this.categoryName,
    required this.title,
    this.description,
    required this.location,
    required this.startTime,
    required this.endTime,
    this.imageUrl,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: _requiredInt(json['id'], 'id'),
      organizerId: _optionalInt(json['organizerId']),
      organizerName: json['organizerName'] as String?,
      categoryId: _optionalInt(json['categoryId']),
      categoryName: json['categoryName'] as String?,
      title: _requiredString(json['title'], 'title'),
      description: json['description'] as String?,
      location: _requiredString(json['location'], 'location'),
      startTime: _requiredDate(json['startTime'], 'startTime'),
      endTime: _requiredDate(json['endTime'], 'endTime'),
      imageUrl: json['imageUrl'] as String?,
      status: _requiredString(json['status'], 'status'),
      createdAt: _optionalDate(json['createdAt']),
      updatedAt: _optionalDate(json['updatedAt']),
    );
  }
  static int _requiredInt(dynamic value, String field) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Trường $field không hợp lệ.');
  }

  static int? _optionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw const FormatException('ID không hợp lệ.');
  }

  static String _requiredString(dynamic value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw FormatException('Trường $field không hợp lệ');
  }

  static DateTime _requiredDate(dynamic value, String field) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Trường $field không hợp lệ');
  }

  static DateTime? _optionalDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    throw const FormatException('Ngày giờ không hợp lệ.');
  }
}
