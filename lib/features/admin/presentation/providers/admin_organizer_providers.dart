import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/admin_organizer.dart';
import '../../data/repositories/admin_organizer_repository.dart';

final adminOrganizerRepositoryProvider = Provider<AdminOrganizerRepository>((
  ref,
) {
  return AdminOrganizerRepository(ref.watch(dioProvider));
});

final adminOrganizersProvider = FutureProvider.autoDispose<List<AdminOrganizer>>(
  (ref) async {
    final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
    if (userId == null) {
      return const [];
    }
    return ref.watch(adminOrganizerRepositoryProvider).getOrganizers();
  },
);
