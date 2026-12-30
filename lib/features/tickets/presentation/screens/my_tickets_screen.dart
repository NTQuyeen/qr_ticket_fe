import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/ticket_divider.dart';
import '../../../bookings/data/models/booking_response.dart';
import '../providers/ticket_providers.dart';

class MyTicketsScreen extends ConsumerStatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  ConsumerState<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends ConsumerState<MyTicketsScreen> {
  String _selectedStatus = 'ALL';

  String _formatDateTime(DateTime? date) {
    if (date == null) return 'Chưa có thông tin';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute • $day/$month/${local.year}';
  }

  ({String label, Color fg, Color bg}) _statusStyle(String status) {
    switch (status.toUpperCase()) {
      case 'VALID':
        return (
          label: 'Còn hiệu lực',
          fg: AppColors.success,
          bg: AppColors.successSoft,
        );
      case 'USED':
        return (
          label: 'Đã check-in',
          fg: AppColors.warning,
          bg: AppColors.warningSoft,
        );
      case 'CANCELLED':
        return (label: 'Đã hủy', fg: AppColors.error, bg: AppColors.errorSoft);
      default:
        return (
          label: status,
          fg: AppColors.textSecondary,
          bg: AppColors.surfaceMuted,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(myTicketsProvider);
    final allTickets = ticketsAsync.value ?? const <TicketResponse>[];

    int countByStatus(String status) {
      if (status == 'ALL') return allTickets.length;
      return allTickets.where((t) => t.status.toUpperCase() == status).length;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Ví vé QR của tôi',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Đơn đặt vé',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/my-bookings'),
          ),
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(myTicketsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                _buildStatusChip('ALL', 'Tất cả', countByStatus('ALL')),
                const SizedBox(width: 8),
                _buildStatusChip(
                  'VALID',
                  'Còn hiệu lực',
                  countByStatus('VALID'),
                ),
                const SizedBox(width: 8),
                _buildStatusChip('USED', 'Đã check-in', countByStatus('USED')),
                const SizedBox(width: 8),
                _buildStatusChip(
                  'CANCELLED',
                  'Đã hủy',
                  countByStatus('CANCELLED'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => AppErrorState(
                title: 'Không thể tải danh sách vé',
                message: error.toString(),
                onRetry: () => ref.invalidate(myTicketsProvider),
              ),
              data: (tickets) {
                final filtered = _selectedStatus == 'ALL'
                    ? tickets
                    : tickets
                          .where(
                            (t) => t.status.toUpperCase() == _selectedStatus,
                          )
                          .toList();

                if (filtered.isEmpty) {
                  final isAll = _selectedStatus == 'ALL';
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(myTicketsProvider);
                      await ref.read(myTicketsProvider.future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 56),
                        AppEmptyState(
                          icon: Icons.confirmation_number_outlined,
                          title: isAll
                              ? 'Bạn chưa có vé sự kiện nào'
                              : 'Không có vé ở trạng thái này',
                          subtitle: isAll
                              ? 'Khám phá các sự kiện sắp diễn ra và đặt vé để lưu mã QR tại đây.'
                              : 'Chọn mục "Tất cả" để xem toàn bộ vé trong ví của bạn.',
                          actionLabel: isAll ? null : 'Xem tất cả vé',
                          onAction: isAll
                              ? null
                              : () => setState(() => _selectedStatus = 'ALL'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(myTicketsProvider);
                    await ref.read(myTicketsProvider.future);
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return _buildTicketCard(context, filtered[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String value, String label, int count) {
    final selected = _selectedStatus == value;
    final text = count > 0 ? '$label ($count)' : label;
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      onSelected: (_) {
        setState(() => _selectedStatus = value);
      },
    );
  }

  Widget _buildTicketCard(BuildContext context, TicketResponse ticket) {
    final style = _statusStyle(ticket.status);
    final isCancelled = ticket.status.toUpperCase() == 'CANCELLED';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/ticket-qr', extra: ticket),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Accent top strip showing ticket status at a glance
              Container(height: 4, color: style.fg),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            ticket.eventTitle ?? 'Sự kiện',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        StatusBadge(
                          label: style.label,
                          foregroundColor: style.fg,
                          backgroundColor: style.bg,
                          showDot: true,
                        ),
                      ],
                    ),
                    if (ticket.ticketTypeName != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ticket.ticketTypeName!,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (ticket.eventStartTime != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _formatDateTime(ticket.eventStartTime),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (ticket.eventLocation != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              ticket.eventLocation!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const TicketNotchDivider(
                notchColor: AppColors.background,
                dashColor: AppColors.border,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MÃ VÉ',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ticket.ticketCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isCancelled
                            ? AppColors.errorSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCancelled
                                ? Icons.block_rounded
                                : Icons.qr_code_2_rounded,
                            size: 18,
                            color: isCancelled
                                ? AppColors.error
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isCancelled ? 'Đã hủy' : 'Mở QR',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isCancelled
                                  ? AppColors.error
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
