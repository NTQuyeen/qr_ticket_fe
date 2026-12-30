import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/ticket_type.dart';

class TicketSelectionSection extends StatefulWidget {
  final List<TicketType> ticketTypes;

  // Allows the parent screen to synchronize or reset selected quantities.
  final Map<int, int>? selectedQuantities;

  // Reports selected ticket quantities back to the parent screen.
  final ValueChanged<Map<int, int>>? onSelectionChanged;

  final bool showTitle;
  final bool showSummaryCard;

  const TicketSelectionSection({
    super.key,
    required this.ticketTypes,
    this.selectedQuantities,
    this.onSelectionChanged,
    this.showTitle = true,
    this.showSummaryCard = true,
  });

  @override
  State<TicketSelectionSection> createState() {
    return _TicketSelectionSectionState();
  }
}

class _TicketSelectionSectionState extends State<TicketSelectionSection> {
  final Map<int, int> _selectedQuantities = {};

  @override
  void initState() {
    super.initState();
    if (widget.selectedQuantities != null) {
      _selectedQuantities.addAll(widget.selectedQuantities!);
    }
    _clampSelectionToInventory();
  }

  @override
  void didUpdateWidget(covariant TicketSelectionSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedQuantities != null &&
        !_mapsEqual(_selectedQuantities, widget.selectedQuantities!)) {
      _selectedQuantities
        ..clear()
        ..addAll(widget.selectedQuantities!);
    }
    if (_clampSelectionToInventory()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onSelectionChanged?.call(
          Map<int, int>.from(_selectedQuantities),
        );
      });
    }
  }

  bool _mapsEqual(Map<int, int> a, Map<int, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  bool _clampSelectionToInventory() {
    var changed = false;
    final availableById = {
      for (final t in widget.ticketTypes) t.id: t.availableQuantity,
    };
    final keys = _selectedQuantities.keys.toList();
    for (final id in keys) {
      final available = availableById[id] ?? 0;
      final current = _selectedQuantities[id] ?? 0;
      if (available <= 0) {
        _selectedQuantities.remove(id);
        changed = true;
      } else if (current > available) {
        _selectedQuantities[id] = available;
        changed = true;
      }
    }
    return changed;
  }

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
    if (price <= 0) return 'Miễn phí';
    final value = price.toStringAsFixed(0);
    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute $day/$month/$year';
  }

  StatusBadge _buildStockBadge(TicketType ticket) {
    if (ticket.availableQuantity <= 0) {
      return const StatusBadge(
        label: 'Đã hết vé',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorSoft,
        showDot: true,
      );
    }
    if (ticket.availableQuantity <= 10) {
      return StatusBadge(
        label: 'Sắp hết • Còn ${ticket.availableQuantity} vé',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningSoft,
        showDot: true,
      );
    }
    return StatusBadge(
      label: 'Còn ${ticket.availableQuantity} vé',
      foregroundColor: AppColors.success,
      backgroundColor: AppColors.successSoft,
      showDot: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text(
            'Chọn loại vé',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...widget.ticketTypes.map((ticket) {
          final quantity = _quantityOf(ticket);
          final isSoldOut = ticket.availableQuantity <= 0;
          final isSelected = quantity > 0;
          final hasSaleWindow =
              ticket.saleStart != null || ticket.saleEnd != null;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primarySoft.withValues(alpha: 0.45)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 1.6 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildStockBadge(ticket),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _formatPrice(ticket.price),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: ticket.price <= 0
                            ? AppColors.accent
                            : AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                if (ticket.description != null &&
                    ticket.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    ticket.description!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (hasSaleWindow) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          ticket.saleStart != null && ticket.saleEnd != null
                              ? '${_formatDateTime(ticket.saleStart!)} - ${_formatDateTime(ticket.saleEnd!)}'
                              : ticket.saleStart != null
                              ? 'Mở bán từ ${_formatDateTime(ticket.saleStart!)}'
                              : 'Đóng bán lúc ${_formatDateTime(ticket.saleEnd!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                Row(
                  children: [
                    Text(
                      isSelected ? 'Đã chọn $quantity vé' : 'Chọn số lượng',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Giảm số lượng vé ${ticket.name}',
                      onPressed: quantity > 0
                          ? () => _updateQuantity(ticket, quantity - 1)
                          : null,
                      color: AppColors.primary,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '$quantity',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tăng số lượng vé ${ticket.name}',
                      onPressed:
                          !isSoldOut && quantity < ticket.availableQuantity
                          ? () => _updateQuantity(ticket, quantity + 1)
                          : null,
                      color: AppColors.primary,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        if (widget.showSummaryCard) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng số vé',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      '$_totalQuantity vé',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng tiền',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _totalPrice <= 0 ? '0 đ' : _formatPrice(_totalPrice),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
