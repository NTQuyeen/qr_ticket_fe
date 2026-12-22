import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/payment_response.dart';
import '../../data/models/vnpay_models.dart';
import '../../data/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(dioProvider));
});

final createVnpayUrlProvider =
    Provider<Future<VnpayCreateUrlResponse> Function(int)>((ref) {
      final repository = ref.watch(paymentRepositoryProvider);
      return repository.createVnpayUrl;
    });

final verifyVnpayReturnProvider =
    Provider<Future<VnpayVerifyResponse> Function(Map<String, String>)>((ref) {
      final repository = ref.watch(paymentRepositoryProvider);
      return repository.verifyVnpayReturn;
    });

final cancelPendingPaymentProvider = Provider<Future<void> Function(int)>((
  ref,
) {
  final repository = ref.watch(paymentRepositoryProvider);
  return repository.cancelPendingBooking;
});

final bookingPaymentsProvider = FutureProvider.autoDispose
    .family<List<PaymentResponse>, int>((ref, bookingId) {
      return ref.watch(paymentRepositoryProvider).getPaymentHistory(bookingId);
    });
