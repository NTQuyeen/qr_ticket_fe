class OrganizerEventAttendee {
  final int bookingId;
  final String bookingCode;
  final String name;
  final String email;
  final String ticketTypeName;
  final int quantity;
  final int checkedInTickets;
  final int notCheckedInTickets;
  final int cancelledTickets;

  const OrganizerEventAttendee({
    required this.bookingId,
    required this.bookingCode,
    required this.name,
    required this.email,
    required this.ticketTypeName,
    required this.quantity,
    required this.checkedInTickets,
    required this.notCheckedInTickets,
    required this.cancelledTickets,
  });

  factory OrganizerEventAttendee.fromJson(Map<String, dynamic> json) {
    return OrganizerEventAttendee(
      bookingId: (json['bookingId'] as num).toInt(),
      bookingCode: json['bookingCode'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      ticketTypeName: json['ticketTypeName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      checkedInTickets: (json['checkedInTickets'] as num).toInt(),
      notCheckedInTickets: (json['notCheckedInTickets'] as num).toInt(),
      cancelledTickets: (json['cancelledTickets'] as num).toInt(),
    );
  }
}
