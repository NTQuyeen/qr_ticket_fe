import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/booking_response.dart';
import '../providers/booking_providers.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';

class BookingResultScreen extends ConsumerStatefulWidget {
  final BookingResponse booking;

  const BookingResultScreen({super.key, required this.booking});

  @override
  ConsumerState<BookingResultScreen> createState() =>
      _BookingResultScreenState();
}

class _BookingResultScreenState extends ConsumerState<BookingResultScreen> {
  bool _isCancelling = false;
  late bool _isCancelled;

  @override
  void initState() {
    super.initState();
    _isCancelled = widget.booking.status.toUpperCase() == 'CANCELLED';
  }

  String _formatPrice(num price) {
    final value = price.toStringAsFixed(0);

    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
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

  Future<void> _cancelBooking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận hủy vé'),
        content: const Text(
          'Bạn có chắc chắn muốn hủy đơn đặt vé này không?\n\n'
          'Lưu ý: Chỉ được hủy trước thời điểm sự kiện ít nhất 24 giờ. '
          'Booking có vé đã Check-in sẽ không thể hủy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Quay lại'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);

    try {
      final cancelBooking = ref.read(cancelBookingProvider);

      await cancelBooking(widget.booking.id);

      if (!mounted) return;

      setState(() {
        _isCancelled = true;
      });

      ref.invalidate(myBookingsProvider);
      ref.invalidate(myTicketsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy Booking thành công.'),
          backgroundColor: Colors.green,
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể hủy Booking: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final isCancelled = _isCancelled;
    final status = isCancelled ? 'CANCELLED' : booking.status;
    final isPending = status.toUpperCase() == 'PENDING';
    final tickets = booking.items.expand((item) => item.tickets).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đặt vé')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            isCancelled
                ? Icons.cancel
                : isPending
                ? Icons.hourglass_top
                : Icons.check_circle,
            color: isCancelled
                ? Colors.red
                : isPending
                ? Colors.orange
                : Colors.green,
            size: 76,
          ),
          const SizedBox(height: 16),
          Text(
            isCancelled
                ? 'Booking đã bị hủy'
                : isPending
                ? 'Đơn vé đang chờ thanh toán'
                : 'Thông tin đặt vé',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Mã đặt vé: ${booking.bookingCode}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Thông tin Booking
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booking #${booking.id}'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Trạng thái:'),
                      const Spacer(),
                      Text(
                        _statusText(status),
                        style: TextStyle(
                          color: _statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    'Tổng tiền: ${_formatPrice(booking.totalAmount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (booking.latestPayment != null) ...[
                    const Divider(height: 24),
                    Text('Phương thức: ${booking.latestPayment!.method}'),
                    if (booking.latestPayment!.gatewayTransactionNo != null &&
                        booking.latestPayment!.gatewayTransactionNo!.isNotEmpty)
                      Text(
                        'Mã GD VNPay: ${booking.latestPayment!.gatewayTransactionNo}',
                      ),
                  ],
                  const Divider(height: 24),
                  const Text(
                    'Danh sách loại vé',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  ...booking.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.ticketTypeName} x ${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text('Đơn giá: ${_formatPrice(item.unitPrice)}'),
                          Text('Thành tiền: ${_formatPrice(item.subtotal)}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Danh sách vé và QR
          const Text(
            'Vé của bạn',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          if (tickets.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Booking chưa có danh sách vé.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...tickets.map((ticket) {
              final ticketCancelled =
                  isCancelled || ticket.status.toUpperCase() == 'CANCELLED';

              return Card(
                child: ListTile(
                  leading: Icon(
                    ticketCancelled
                        ? Icons.cancel_outlined
                        : Icons.confirmation_num_outlined,
                    color: ticketCancelled ? Colors.red : Colors.blue,
                  ),
                  title: Text(ticket.ticketCode),
                  subtitle: Text(
                    'Trạng thái: ${ticketCancelled ? 'Đã hủy' : ticket.status}',
                  ),
                  trailing: ticketCancelled
                      ? const Icon(Icons.block, color: Colors.red)
                      : const Icon(Icons.qr_code),
                  onTap: ticketCancelled
                      ? null
                      : () {
                          context.push('/ticket-qr', extra: ticket);
                        },
                ),
              );
            }),

          const SizedBox(height: 20),
          if (isPending && !booking.isExpired) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  context.push('/payment', extra: booking);
                },
                icon: const Icon(Icons.payment),
                label: const Text('Tiếp tục thanh toán VNPay'),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Chỉ cho phép hủy Booking còn hiệu lực.
          if (status.toUpperCase() == 'CONFIRMED')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isCancelling ? null : _cancelBooking,
                icon: _isCancelling
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cancel_outlined),
                label: Text(_isCancelling ? 'Đang hủy...' : 'Hủy Booking'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),

          const SizedBox(height: 12),

          FilledButton(
            onPressed: () {
              context.go('/events');
            },
            child: const Text('Quay về trang chủ'),
          ),
        ],
      ),
    );
  }
}
