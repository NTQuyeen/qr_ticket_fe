import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    return '$hour:$minute - $day/$month/${local.year}';
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'VALID':
        return 'Còn hiệu lực';
      case 'USED':
        return 'Đã check-in';
      case 'CANCELLED':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'VALID':
        return Colors.green;
      case 'USED':
        return Colors.orange;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(myTicketsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ví vé QR của tôi'),
        actions: [
          IconButton(
            tooltip: 'Đơn đặt vé',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/my-bookings'),
          ),
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(myTicketsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh lọc theo trạng thái vé
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                _buildStatusChip('ALL', 'Tất cả'),
                const SizedBox(width: 8),
                _buildStatusChip('VALID', 'Còn hiệu lực'),
                const SizedBox(width: 8),
                _buildStatusChip('USED', 'Đã check-in'),
                const SizedBox(width: 8),
                _buildStatusChip('CANCELLED', 'Đã hủy'),
              ],
            ),
          ),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      const Text('Không thể tải danh sách vé.'),
                      const SizedBox(height: 8),
                      Text(error.toString(), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => ref.invalidate(myTicketsProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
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
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(myTicketsProvider);
                      await ref.read(myTicketsProvider.future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 130),
                        const Icon(
                          Icons.qr_code_2_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            _selectedStatus == 'ALL'
                                ? 'Bạn chưa có vé sự kiện nào.'
                                : 'Không có vé ở trạng thái này.',
                          ),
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
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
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

  Widget _buildStatusChip(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedStatus == value,
      onSelected: (_) {
        setState(() => _selectedStatus = value);
      },
    );
  }

  Widget _buildTicketCard(BuildContext context, TicketResponse ticket) {
    final statusColor = _statusColor(ticket.status);
    final isCancelled = ticket.status.toUpperCase() == 'CANCELLED';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/ticket-qr', extra: ticket),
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
                      ticket.eventTitle ?? 'Sự kiện',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(
                      _statusLabel(ticket.status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              if (ticket.ticketTypeName != null) ...[
                const SizedBox(height: 6),
                Text('Loại vé: ${ticket.ticketTypeName}'),
              ],
              if (ticket.eventStartTime != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(_formatDateTime(ticket.eventStartTime)),
                    ),
                  ],
                ),
              ],
              if (ticket.eventLocation != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16),
                    const SizedBox(width: 6),
                    Expanded(child: Text(ticket.eventLocation!)),
                  ],
                ),
              ],
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Mã vé: ${ticket.ticketCode}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Icon(
                    isCancelled ? Icons.block : Icons.qr_code_2,
                    color: isCancelled ? Colors.red : Colors.blue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
