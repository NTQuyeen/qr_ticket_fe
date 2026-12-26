import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../events/data/models/event_category.dart';
import '../../data/repositories/admin_category_repository.dart';

final adminCategoryRepositoryProvider = Provider<AdminCategoryRepository>((
  ref,
) {
  return AdminCategoryRepository(ref.watch(dioProvider));
});

final adminCategoriesProvider = FutureProvider.autoDispose<List<EventCategory>>(
  (ref) async {
    final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
    if (userId == null) {
      return const [];
    }
    return ref.watch(adminCategoryRepositoryProvider).getCategories();
  },
);
