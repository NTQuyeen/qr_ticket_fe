import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../bookings/data/models/booking_response.dart';
import '../../../bookings/presentation/providers/booking_providers.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../providers/payment_providers.dart';
import 'vnpay_webview_screen.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final BookingResponse booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  bool _isSubmitting = false;
  bool _isCancelling = false;
  String? _statusMessage;

  bool get _isExpired => _remaining <= Duration.zero;

  @override
  void initState() {
    super.initState();
    _syncRemainingTime();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _syncRemainingTime(),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _syncRemainingTime() {
    final expiresAt = widget.booking.expiresAt;
    if (expiresAt == null) {
      if (mounted) {
        setState(() => _remaining = Duration.zero);
      }
      _countdownTimer?.cancel();
      return;
    }

    final diff = expiresAt.difference(DateTime.now());
    if (diff <= Duration.zero) {
      _countdownTimer?.cancel();
      if (mounted) {
        setState(() => _remaining = Duration.zero);
      }
      return;
    }

    if (mounted) {
      setState(() => _remaining = diff);
    }
  }

  String _formatCountdown(Duration duration) {
    final safeSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
    final minutes = (safeSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (safeSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatPrice(num price) {
    final value = price.toStringAsFixed(0);
    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  Future<void> _payWithVnpay() async {
    if (_isSubmitting || _isCancelling || _isExpired) return;

    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
    });

    try {
      final createUrl = ref.read(createVnpayUrlProvider);
      final urlResponse = await createUrl(widget.booking.id);
      if (!mounted) return;

      final vnpParams = await Navigator.of(context).push<Map<String, String>?>(
        MaterialPageRoute(
          builder: (_) => VnpayWebViewScreen(
            paymentUrl: urlResponse.paymentUrl,
            returnUrl: urlResponse.returnUrl,
          ),
        ),
      );

      if (!mounted) return;

      if (vnpParams == null || vnpParams.isEmpty) {
        setState(() {
          _statusMessage =
              'Bạn đã đóng cổng thanh toán. Đơn vé vẫn được giữ đến khi hết giờ, bạn có thể thử lại.';
        });
        return;
      }

      final verifyReturn = ref.read(verifyVnpayReturnProvider);
      final verifyResult = await verifyReturn(vnpParams);
      if (!mounted) return;

      ref.invalidate(myBookingsProvider);
      ref.invalidate(myTicketsProvider);

      if (verifyResult.success && verifyResult.booking != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanh toán VNPay thành công! Vé QR đã được tạo.'),
            backgroundColor: Colors.green,
          ),
        );
        context.pushReplacement('/booking-result', extra: verifyResult.booking);
        return;
      }

      setState(() {
        _statusMessage = verifyResult.message.isNotEmpty
            ? verifyResult.message
            : 'Thanh toán chưa hoàn tất. Bạn có thể thử thanh toán lại.';
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _statusMessage = error.message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _statusMessage = 'Lỗi thanh toán: $error');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _cancelPendingBooking() async {
    if (_isSubmitting || _isCancelling) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hủy đơn đặt vé'),
        content: const Text(
          'Bạn có chắc chắn muốn hủy đơn chờ thanh toán này? '
          'Số vé đang giữ sẽ được hoàn lại vào kho ngay lập tức.',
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
      final cancelPayment = ref.read(cancelPendingPaymentProvider);
      await cancelPayment(widget.booking.id);
      if (!mounted) return;

      ref.invalidate(myBookingsProvider);
      ref.invalidate(myTicketsProvider);
      ref.invalidate(eventTicketTypesProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy đơn đặt vé và hoàn lại số lượng vé.'),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/my-bookings');
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể hủy đơn đặt vé: $error'),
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
    final theme = Theme.of(context);
    final isUrgent = !_isExpired && _remaining.inSeconds <= 180;

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán đơn vé')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isExpired
                  ? Colors.red.withValues(alpha: 0.1)
                  : isUrgent
                  ? Colors.orange.withValues(alpha: 0.15)
                  : theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _isExpired ? Icons.timer_off : Icons.timer_outlined,
                  color: _isExpired
                      ? Colors.red
                      : isUrgent
                      ? Colors.deepOrange
                      : theme.colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isExpired
                            ? 'Đơn đặt vé đã hết thời gian giữ chỗ'
                            : 'Thời gian giữ vé còn lại',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isExpired
                            ? 'Vui lòng quay lại trang sự kiện để đặt đơn mới.'
                            : _formatCountdown(_remaining),
                        style: TextStyle(
                          fontSize: _isExpired ? 13 : 24,
                          fontWeight: FontWeight.bold,
                          color: _isExpired
                              ? Colors.red
                              : isUrgent
                              ? Colors.deepOrange
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thông tin đơn vé',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Mã đơn: ${booking.bookingCode}'),
                  const Divider(height: 24),
                  ...booking.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.ticketTypeName} x ${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(_formatPrice(item.subtotal)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Text(
                        'Tổng thanh toán',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatPrice(booking.totalAmount),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFE3F2FD),
                child: Icon(Icons.account_balance, color: Colors.blue),
              ),
              title: Text(
                'VNPay Sandbox (ATM / QR / Nội địa)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('Môi trường thử nghiệm VNPay'),
              trailing: Icon(Icons.check_circle, color: Colors.blue),
            ),
          ),

          if (_statusMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.deepOrange),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_statusMessage!)),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: (_isSubmitting || _isCancelling || _isExpired)
                ? null
                : _payWithVnpay,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.payment),
            label: Text(
              _isSubmitting
                  ? 'Đang kết nối VNPay...'
                  : 'Thanh toán qua VNPay (${_formatPrice(booking.totalAmount)})',
            ),
          ),

          const SizedBox(height: 12),

          if (!_isExpired)
            OutlinedButton.icon(
              onPressed: (_isSubmitting || _isCancelling)
                  ? null
                  : _cancelPendingBooking,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: _isCancelling
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cancel_outlined),
              label: Text(_isCancelling ? 'Đang hủy đơn...' : 'Hủy đơn đặt vé'),
            ),

          if (_isExpired)
            OutlinedButton(
              onPressed: () => context.go('/events'),
              child: const Text('Quay về danh sách sự kiện'),
            ),
        ],
      ),
    );
  }
}
