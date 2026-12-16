class BookingResponse {
  final int id;
  final String bookingCode;
  final int userId;
  final double totalAmount;
  final String status;
  final DateTime? bookedAt;
  final DateTime? updatedAt;
  final List<BookingItemResponse> items;

  const BookingResponse({
    required this.id,
    required this.bookingCode,
    required this.userId,
    required this.totalAmount,
    required this.status,
    this.bookedAt,
    this.updatedAt,
    required this.items,
  });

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
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'].toString()),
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

  const TicketResponse({
    required this.id,
    required this.ticketCode,
    required this.qrToken,
    required this.status,
    this.createdAt,
  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    return TicketResponse(
      id: (json['id'] as num).toInt(),
      ticketCode: json['ticketCode'] as String,
      qrToken: json['qrToken'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
  }
}
