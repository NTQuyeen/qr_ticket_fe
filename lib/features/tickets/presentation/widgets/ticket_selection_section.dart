import 'package:flutter/material.dart';

import '../../data/models/ticket_type.dart';

class TicketSelectionSection extends StatefulWidget {
  final List<TicketType> ticketTypes;

  // Trả danh sách vé đã chọn ra ngoài để bước 3 sử dụng.
  final ValueChanged<Map<int, int>>? onSelectionChanged;

  const TicketSelectionSection({
    super.key,
    required this.ticketTypes,
    this.onSelectionChanged,
  });

  @override
  State<TicketSelectionSection> createState() {
    return _TicketSelectionSectionState();
  }
}

class _TicketSelectionSectionState extends State<TicketSelectionSection> {
  final Map<int, int> _selectedQuantities = {};

  int _quantityOf(TicketType ticket) {
    return _selectedQuantities[ticket.id] ?? 0;
  }

  void _updateQuantity(TicketType ticket, int newQuantity) {
    if (newQuantity < 0 || newQuantity > ticket.availableQuantity) {
      return;
    }
    setState(() {
      if (newQuantity == 0) {
        _selectedQuantities.remove(ticket.id);
      } else {
        _selectedQuantities[ticket.id] = newQuantity;
      }
    });

    widget.onSelectionChanged?.call(Map<int, int>.from(_selectedQuantities));
  }

  double get _totalPrice {
    double total = 0;
    for (final ticket in widget.ticketTypes) {
      final quantity = _quantityOf(ticket);
      total += ticket.price * quantity;
    }
    return total;
  }

  int get _totalQuantity {
    return _selectedQuantities.values.fold(
      0,
      (total, quantity) => total + quantity,
    );
  }

  String _formatPrice(num price) {
    final value = price.toStringAsFixed(0);

    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Không giới hạn';

    final local = dateTime.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$hour:$minute - $day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chọn loại vé',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.ticketTypes.map((ticket) {
          final quantity = _quantityOf(ticket);
          final isSoldOut = ticket.availableQuantity <= 0;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          ticket.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _formatPrice(ticket.price),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (ticket.description != null &&
                      ticket.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(ticket.description!),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    isSoldOut
                        ? 'Đã Hết Vé'
                        : 'Còn ${ticket.availableQuantity} vé',
                    style: TextStyle(
                      color: isSoldOut
                          ? theme.colorScheme.error
                          : theme.colorScheme.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bắt đầu bán: ${_formatDateTime(ticket.saleStart)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kết thúc bán: ${_formatDateTime(ticket.saleEnd)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: quantity > 0
                            ? () => _updateQuantity(ticket, quantity - 1)
                            : null,
                        icon: Icon(Icons.remove_circle_outline),
                      ),
                      SizedBox(
                        width: 36,
                        child: Text(
                          '$quantity',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed:
                            !isSoldOut && quantity < ticket.availableQuantity
                            ? () => _updateQuantity(ticket, quantity + 1)
                            : null,
                        icon: Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng Số Vé'),
                    Text(
                      '$_totalQuantity vé',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng Tiền'),
                    Text(
                      _formatPrice(_totalPrice),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
