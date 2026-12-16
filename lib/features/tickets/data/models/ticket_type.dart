class TicketType {
  final int id;
  final int eventId;
  final String name;
  final String? description;
  final double price;
  final int quantity;
  final int soldQuantity;
  final int availableQuantity;
  final DateTime? saleStart;
  final DateTime? saleEnd;

  const TicketType({
    required this.id,
    required this.eventId,
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    required this.soldQuantity,
    required this.availableQuantity,
    this.saleStart,
    this.saleEnd,
  });
  factory TicketType.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, String field) {
      if (value is int) return value;
      if (value is num) return value.toInt();

      throw FormatException('Trường $field không hợp lệ.');
    }

    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ??
            (throw const FormatException('Giá vé không hợp lệ'));
      }
      throw const FormatException(' Giá vé không hợp lệ');
    }

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String) return DateTime.tryParse(value);
      throw const FormatException('Thời gian bán vé không hợp lệ');
    }

    final quantity = parseInt(json['quantity'], 'quantity');
    final soldQuantity = parseInt(json['soldQuantity'], 'soldQuantity');

    return TicketType(
      id: parseInt(json['id'], 'id'),
      eventId: parseInt(json['eventId'], 'eventId'),
      name: json['name'] as String,
      description: json['description'] as String?,
      price: parseDouble(json['price']),
      quantity: quantity,
      soldQuantity: soldQuantity,
      availableQuantity: json['availableQuantity'] == null
          ? quantity - soldQuantity
          : parseInt(json['availableQuantity'], 'availableQuantity'),
      saleStart: parseDate(json['saleStart']),
      saleEnd: parseDate(json['saleEnd']),
    );
  }
}
