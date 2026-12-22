class ApiEndpoints {
  ApiEndpoints._();

  // Authentication
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';

  // Public events
  static const String events = '/api/events';

  static String eventDetail(int eventId) => '/api/events/$eventId';

  static String eventsByCategory(int categoryId) =>
      '/api/events/category/$categoryId';

  static String eventTicketTypes(int eventId) =>
      '/api/events/$eventId/ticket-types';

  static const String categories = '/api/categories';

  // Organizer - Event CRUD
  static const String organizerEvents = '/api/organizer/events';

  static String organizerEventDetail(int eventId) =>
      '/api/organizer/events/$eventId';

  static String publishOrganizerEvent(int eventId) =>
      '/api/organizer/events/$eventId/publish';

  static String cancelOrganizerEvent(int eventId) =>
      '/api/organizer/events/$eventId/cancel';

  // Organizer - Ticket types
  static String organizerEventTicketType(int eventId) =>
      '/api/organizer/events/$eventId/ticket-types';

  static String organizerTicketTypeDetail(int eventId, int ticketTypeId) =>
      '/api/organizer/events/$eventId/ticket-types/$ticketTypeId';

  // Organizer - Statistics and attendees
  static String organizerEventStatistics(int eventId) =>
      '/api/organizer/events/$eventId/statistics';

  static String organizerEventAttendees(int eventId) =>
      '/api/organizer/events/$eventId/attendees';

  static const String organizerCheckIns = '/api/organizer/check-ins';
  static const String organizerEventImageUpload =
      '/api/organizer/uploads/event-image';

  // Participant
  static const String bookings = '/api/bookings';
  static const String tickets = '/api/tickets';

  static String cancelBooking(int bookingId) =>
      '/api/bookings/$bookingId/cancel';

  static const String favorites = '/api/favorites';
  static String favoriteEvent(int eventId) => '/api/favorites/$eventId';
  // Payments (VNPay)
  static String createVnpayUrl(int bookingId) =>
      '/api/payments/bookings/$bookingId/vnpay-url';
  static const String verifyVnpayReturn = '/api/payments/vnpay/verify-return';
  static String cancelPendingPayment(int bookingId) =>
      '/api/payments/bookings/$bookingId/cancel';
  static String bookingPayments(int bookingId) =>
      '/api/payments/bookings/$bookingId';
  // Admin
  static const String adminCategories = '/api/admin/categories';
  static const String adminOrganizers = '/api/admin/organizers';
  static const String adminParticipants = '/api/admin/participants';
  static const String adminDashboard = '/api/admin/dashboard';
  static const String adminEvents = '/api/admin/events';
  static String cancelAdminEvent(int eventId) =>
      '/api/admin/events/$eventId/cancel';

  // Profile
  static const String profile = '/api/profile';
  static const String changePassword = '/api/profile/password';
}
