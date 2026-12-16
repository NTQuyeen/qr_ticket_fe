import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../events/data/models/event.dart';
import '../../data/repositories/admin_event_repository.dart';

// Repository Provider
final adminEventRepositoryProvider = Provider<AdminEventRepository>((ref) {
  return AdminEventRepository(ref.watch(dioProvider));
});

// Danh sách sự kiện Provider
final adminEventsProvider = FutureProvider<List<Event>>((ref) {
  return ref.watch(adminEventRepositoryProvider).getAllEvents();
});
