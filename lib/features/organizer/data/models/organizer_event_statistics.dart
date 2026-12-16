class OrganizerEventStatistics {
  final int eventId;
  final String eventTitle;
  final int totalTickets;
  final int soldTickets;
  final int remainingTickets;
  final int checkedInTickets;
  final int notCheckedInTickets;
  final int cancelledTickets;

  const OrganizerEventStatistics({
    required this.eventId,
    required this.eventTitle,
    required this.totalTickets,
    required this.soldTickets,
    required this.remainingTickets,
    required this.checkedInTickets,
    required this.notCheckedInTickets,
    required this.cancelledTickets,
  });

  factory OrganizerEventStatistics.fromJson(Map<String, dynamic> json) {
    return OrganizerEventStatistics(
      eventId: (json['eventId'] as num).toInt(),
      eventTitle: json['eventTitle'] as String,
      totalTickets: (json['totalTickets'] as num).toInt(),
      soldTickets: (json['soldTickets'] as num).toInt(),
      remainingTickets: (json['remainingTickets'] as num).toInt(),
      checkedInTickets: (json['checkedInTickets'] as num).toInt(),
      notCheckedInTickets: (json['notCheckedInTickets'] as num).toInt(),
      cancelledTickets: (json['cancelledTickets'] as num).toInt(),
    );
  }
}
