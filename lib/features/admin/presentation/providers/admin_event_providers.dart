import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../events/data/models/event.dart';
import '../../data/repositories/admin_event_repository.dart';

// Repository Provider
final adminEventRepositoryProvider = Provider<AdminEventRepository>((ref) {
  return AdminEventRepository(ref.watch(dioProvider));
});

// Danh sách sự kiện Provider (scoped theo phiên đăng nhập)
final adminEventsProvider = FutureProvider.autoDispose<List<Event>>((
  ref,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    return const [];
  }
  return ref.watch(adminEventRepositoryProvider).getAllEvents();
});
