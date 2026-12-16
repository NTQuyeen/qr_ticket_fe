class CheckInResponse {
  final int checkInId;
  final int ticketId;
  final String ticketCode;
  final String ticketStatus;
  final String message;
  final DateTime? checkedInAt;
  final int checkedInBy;

  const CheckInResponse({
    required this.checkInId,
    required this.ticketId,
    required this.ticketCode,
    required this.ticketStatus,
    required this.message,
    this.checkedInAt,
    required this.checkedInBy,
  });

  factory CheckInResponse.fromJson(Map<String, dynamic> json) {
    return CheckInResponse(
      checkInId: (json['checkInId'] as num).toInt(),
      ticketId: (json['ticketId'] as num).toInt(),
      ticketCode: json['ticketCode'] as String,
      ticketStatus: json['ticketStatus'] as String,
      message: json['message'] as String,
      checkedInAt: json['checkedInAt'] == null
          ? null
          : DateTime.parse(json['checkedInAt'] as String),
      checkedInBy: (json['checkedInBy'] as num).toInt(),
    );
  }
}
