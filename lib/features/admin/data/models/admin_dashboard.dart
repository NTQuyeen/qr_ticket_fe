class AdminDashboard {
  final int totalParticipants;
  final int activeParticipants;

  final int totalOrganizers;
  final int activeOrganizers;

  final int totalCategories;

  final int totalEvents;
  final int publishedEvents;
  final int cancelledEvents;

  final int confirmedBookings;
  final int soldTickets;
  final int checkedInTickets;

  final double confirmedBookingValue;

  const AdminDashboard({
    required this.totalParticipants,
    required this.activeParticipants,
    required this.totalOrganizers,
    required this.activeOrganizers,
    required this.totalCategories,
    required this.totalEvents,
    required this.publishedEvents,
    required this.cancelledEvents,
    required this.confirmedBookings,
    required this.soldTickets,
    required this.checkedInTickets,
    required this.confirmedBookingValue,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    return AdminDashboard(
      totalParticipants: (json['totalParticipants'] as num).toInt(),
      activeParticipants: (json['activeParticipants'] as num).toInt(),

      totalOrganizers: (json['totalOrganizers'] as num).toInt(),
      activeOrganizers: (json['activeOrganizers'] as num).toInt(),

      totalCategories: (json['totalCategories'] as num).toInt(),

      totalEvents: (json['totalEvents'] as num).toInt(),
      publishedEvents: (json['publishedEvents'] as num).toInt(),
      cancelledEvents: (json['cancelledEvents'] as num).toInt(),

      confirmedBookings: (json['confirmedBookings'] as num).toInt(),
      soldTickets: (json['soldTickets'] as num).toInt(),
      checkedInTickets: (json['checkedInTickets'] as num).toInt(),

      confirmedBookingValue: (json['confirmedBookingValue'] as num).toDouble(),
    );
  }
}
