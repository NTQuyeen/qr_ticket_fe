import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/booking_remote_data_source.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/models/booking_request.dart';
import '../../data/models/booking_response.dart';

final bookingRemoteDataSourceProvider = Provider<BookingRemoteDataSource>((
  ref,
) {
  return BookingRemoteDataSource(ref.watch(dioProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(
    remoteDataSource: ref.watch(bookingRemoteDataSourceProvider),
  );
});

final createBookingProvider =
    Provider<Future<BookingResponse> Function(BookingRequest)>((ref) {
      final repository = ref.watch(bookingRepositoryProvider);
      return (request) {
        return repository.createBooking(request);
      };
    });

final myBookingsProvider = FutureProvider.autoDispose<List<BookingResponse>>((
  ref,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    return const [];
  }
  return ref.watch(bookingRepositoryProvider).getMyBookings();
});

final bookingDetailProvider = FutureProvider.autoDispose
    .family<BookingResponse, int>((ref, id) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        throw const ApiException('Bạn chưa đăng nhập.');
      }
      return ref.watch(bookingRepositoryProvider).getBookingById(id);
    });

final cancelBookingProvider = Provider<Future<void> Function(int)>((ref) {
  final repository = ref.watch(bookingRepositoryProvider);

  return (bookingId) {
    return repository.cancelBooking(bookingId);
  };
});
