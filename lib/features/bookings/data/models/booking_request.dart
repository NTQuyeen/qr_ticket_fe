class BookingItemRequest {
  final int ticketTypeId;
  final int quantity;

  const BookingItemRequest({
    required this.ticketTypeId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {'ticketTypeId': ticketTypeId, 'quantity': quantity};
  }
}

class BookingRequest {
  final List<BookingItemRequest> items;

  const BookingRequest({required this.items});

  Map<String, dynamic> toJson() {
    return {'items': items.map((item) => item.toJson()).toList()};
  }
}
