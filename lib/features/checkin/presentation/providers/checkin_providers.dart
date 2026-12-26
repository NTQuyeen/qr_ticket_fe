import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/checkin_remote_data_source.dart';
import '../../data/repositories/checkin_repository.dart';
import '../../data/models/checkin_response.dart';
import '../../data/datasources/checkin_history_remote_data_source.dart';
import '../../data/models/checkin_history_response.dart';

final checkInRemoteDataSourceProvider = Provider<CheckInRemoteDataSource>((
  ref,
) {
  return CheckInRemoteDataSource(ref.watch(dioProvider));
});

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  return CheckInRepository(
    remoteDataSource: ref.watch(checkInRemoteDataSourceProvider),
  );
});

final checkInProvider = FutureProvider.autoDispose
    .family<CheckInResponse, String>((ref, qrToken) {
      return ref.watch(checkInRepositoryProvider).checkIn(qrToken);
    });

final checkInHistoryRemoteDataSourceProvider =
    Provider<CheckInHistoryRemoteDataSource>((ref) {
      return CheckInHistoryRemoteDataSource(ref.watch(dioProvider));
    });

final checkInHistoryProvider = FutureProvider.autoDispose
    .family<List<CheckInHistoryResponse>, int>((ref, eventId) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        return const [];
      }
      return ref
          .watch(checkInHistoryRemoteDataSourceProvider)
          .getHistory(eventId);
    });
