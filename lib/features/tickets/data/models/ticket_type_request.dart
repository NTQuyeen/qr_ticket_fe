class TicketTypeRequest {
  final String name;
  final String? description;
  final double price;
  final int quantity;
  final DateTime? saleStart;
  final DateTime? saleEnd;

  const TicketTypeRequest({
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    this.saleStart,
    this.saleEnd,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'saleStart': saleStart?.toIso8601String(),
      'saleEnd': saleEnd?.toIso8601String(),
    };
  }
}
