import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/booking_response.dart';
import '../providers/booking_providers.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  String _formatPrice(num price) {
    final value = price.toStringAsFixed(0);

    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Không có thông tin';

    final localDate = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(localDate.day)}/'
        '${twoDigits(localDate.month)}/'
        '${localDate.year} '
        '${twoDigits(localDate.hour)}:'
        '${twoDigits(localDate.minute)}';
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _statusText(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return 'Đã xác nhận';
      case 'CANCELLED':
        return 'Đã hủy';
      case 'PENDING':
        return 'Chờ thanh toán';
      default:
        return status;
    }
  }

  void _openBooking(BuildContext context, BookingResponse booking) {
    if (booking.isPending && !booking.isExpired) {
      context.push('/payment', extra: booking);
    } else {
      context.push('/booking-result', extra: booking);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vé Của Tôi'),
        actions: [
          IconButton(
            tooltip: 'Tải Lại',
            onPressed: () {
              ref.invalidate(myBookingsProvider);
            },
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 52, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Không thể tải danh sách vé',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(myBookingsProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử Lại'),
                ),
              ],
            ),
          ),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(myBookingsProvider);
                await ref.read(myBookingsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 130),
                  Icon(
                    Icons.confirmation_number_outlined,
                    size: 72,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 36),
                  Center(
                    child: Text(
                      'Bạn chưa có đơn đặt vé nào',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Hãy khám phá các sự kiện và đặt vé ngay',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myBookingsProvider);
              await ref.read(myBookingsProvider.future);
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return _BookingCard(
                  booking: booking,
                  formatPrice: _formatPrice,
                  formatDate: _formatDate,
                  statusColor: _statusColor,
                  statusText: _statusText,
                  onTap: () => _openBooking(context, booking),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingResponse booking;
  final String Function(num) formatPrice;
  final String Function(DateTime?) formatDate;
  final Color Function(String) statusColor;
  final String Function(String) statusText;
  final VoidCallback onTap;

  const _BookingCard({
    required this.booking,
    required this.formatPrice,
    required this.formatDate,
    required this.statusColor,
    required this.statusText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ticketCount = booking.items.fold<int>(
      0,
      (total, item) => total + item.tickets.length,
    );

    final itemCount = booking.items.fold<int>(
      0,
      (total, item) => total + item.quantity,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      booking.bookingCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: statusColor(booking.status),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusText(booking.status),
                    style: TextStyle(
                      color: statusColor(booking.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text('Ngày đặt: ${formatDate(booking.bookedAt)}'),
              const SizedBox(height: 8),
              Text('Số lượng: $itemCount vé'),
              const SizedBox(height: 8),
              Text('Mã QR đã tạo: $ticketCount vé'),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Tổng tiền:'),
                  const Spacer(),
                  Text(
                    formatPrice(booking.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    booking.isPending && !booking.isExpired
                        ? 'Tiếp tục thanh toán'
                        : 'Xem chi tiết',
                    style: TextStyle(
                      color: booking.isPending && !booking.isExpired
                          ? Colors.orange
                          : Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: booking.isPending && !booking.isExpired
                        ? Colors.orange
                        : Colors.blue,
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
