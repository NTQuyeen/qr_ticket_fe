class EventRequest {
  final int categoryId;
  final String title;
  final String? description;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String? imageUrl;

  const EventRequest({
    required this.categoryId,
    required this.title,
    this.description,
    required this.location,
    required this.startTime,
    required this.endTime,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'location': location,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }
}
