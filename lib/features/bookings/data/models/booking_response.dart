import '../../../payments/data/models/payment_response.dart';

class BookingResponse {
  final int id;
  final String bookingCode;
  final int userId;
  final double totalAmount;
  final String status;
  final DateTime? bookedAt;
  final DateTime? expiresAt;
  final DateTime? updatedAt;
  final PaymentResponse? latestPayment;
  final List<BookingItemResponse> items;

  const BookingResponse({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.totalAmount,
    required this.status,
    this.bookedAt,
    this.expiresAt,
    this.updatedAt,
    this.latestPayment,
    required this.items,
  });

  bool get isPending => status.toUpperCase() == 'PENDING';

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      id: (json['id'] as num).toInt(),
      bookingCode: json['bookingCode'] as String,
      userId: (json['userId'] as num).toInt(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'] as String,
      bookedAt: json['bookedAt'] == null
          ? null
          : DateTime.tryParse(json['bookedAt'].toString()),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.tryParse(json['expiresAt'].toString()),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'].toString()),
      latestPayment: json['latestPayment'] is Map
          ? PaymentResponse.fromJson(
              Map<String, dynamic>.from(json['latestPayment'] as Map),
            )
          : null,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                BookingItemResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class BookingItemResponse {
  final int id;
  final int ticketTypeId;
  final String ticketTypeName;
  final int quantity;
  final double unitPrice;
  final double subtotal;
  final List<TicketResponse> tickets;

  const BookingItemResponse({
    required this.id,
    required this.ticketTypeId,
    required this.ticketTypeName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    required this.tickets,
  });

  factory BookingItemResponse.fromJson(Map<String, dynamic> json) {
    return BookingItemResponse(
      id: (json['id'] as num).toInt(),
      ticketTypeId: (json['ticketTypeId'] as num).toInt(),
      ticketTypeName: json['ticketTypeName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      tickets: (json['tickets'] as List<dynamic>? ?? [])
          .map(
            (ticket) => TicketResponse.fromJson(ticket as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class TicketResponse {
  final int id;
  final String ticketCode;
  final String qrToken;
  final String status;
  final DateTime? createdAt;

  final int? bookingId;
  final String? bookingCode;
  final String? ticketTypeName;
  final int? eventId;
  final String? eventTitle;
  final String? eventLocation;
  final DateTime? eventStartTime;
  final DateTime? eventEndTime;
  final String? eventImageUrl;

  const TicketResponse({
    required this.id,
    required this.ticketCode,
    required this.qrToken,
    required this.status,
    this.createdAt,
    this.bookingId,
    this.bookingCode,
    this.ticketTypeName,
    this.eventId,
    this.eventTitle,
    this.eventLocation,
    this.eventStartTime,
    this.eventEndTime,
    this.eventImageUrl,
  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    return TicketResponse(
      id: (json['id'] as num).toInt(),
      ticketCode: json['ticketCode'] as String,
      qrToken: json['qrToken'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      bookingId: (json['bookingId'] as num?)?.toInt(),
      bookingCode: json['bookingCode'] as String?,
      ticketTypeName: json['ticketTypeName'] as String?,
      eventId: (json['eventId'] as num?)?.toInt(),
      eventTitle: json['eventTitle'] as String?,
      eventLocation: json['eventLocation'] as String?,
      eventStartTime: json['eventStartTime'] == null
          ? null
          : DateTime.tryParse(json['eventStartTime'].toString()),
      eventEndTime: json['eventEndTime'] == null
          ? null
          : DateTime.tryParse(json['eventEndTime'].toString()),
      eventImageUrl: json['eventImageUrl'] as String?,
    );
  }
}
