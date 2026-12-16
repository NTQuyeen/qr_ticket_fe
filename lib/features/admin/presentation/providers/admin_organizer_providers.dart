import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/admin_organizer.dart';
import '../../data/repositories/admin_organizer_repository.dart';

final adminOrganizerRepositoryProvider = Provider<AdminOrganizerRepository>((
  ref,
) {
  return AdminOrganizerRepository(ref.watch(dioProvider));
});

final adminOrganizersProvider = FutureProvider<List<AdminOrganizer>>((ref) {
  return ref.watch(adminOrganizerRepositoryProvider).getOrganizers();
});
