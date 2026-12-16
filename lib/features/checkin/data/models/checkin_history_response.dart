class CheckInHistoryResponse {
  final int checkInId;
  final int eventId;
  final String eventTitle;
  final int ticketId;
  final String ticketCode;
  final String ticketStatus;
  final String bookingCode;
  final String participantName;
  final String participantEmail;
  final String ticketTypeName;
  final DateTime checkedInAt;
  final String checkedInByName;

  const CheckInHistoryResponse({
    required this.checkInId,
    required this.eventId,
    required this.eventTitle,
    required this.ticketId,
    required this.ticketCode,
    required this.ticketStatus,
    required this.bookingCode,
    required this.participantName,
    required this.participantEmail,
    required this.ticketTypeName,
    required this.checkedInAt,
    required this.checkedInByName,
  });

  factory CheckInHistoryResponse.fromJson(Map<String, dynamic> json) {
    return CheckInHistoryResponse(
      checkInId: (json['checkInId'] as num).toInt(),
      eventId: (json['eventId'] as num).toInt(),
      eventTitle: json['eventTitle'] as String,
      ticketId: (json['ticketId'] as num).toInt(),
      ticketCode: json['ticketCode'] as String,
      ticketStatus: json['ticketStatus'] as String,
      bookingCode: json['bookingCode'] as String,
      participantName: json['participantName'] as String,
      participantEmail: json['participantEmail'] as String,
      ticketTypeName: json['ticketTypeName'] as String,
      checkedInAt: DateTime.parse(json['checkedInAt'] as String),
      checkedInByName: json['checkedInByName'] as String,
    );
  }
}
