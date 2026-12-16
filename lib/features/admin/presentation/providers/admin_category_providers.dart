import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../events/data/models/event_category.dart';
import '../../data/repositories/admin_category_repository.dart';

final adminCategoryRepositoryProvider = Provider<AdminCategoryRepository>((
  ref,
) {
  return AdminCategoryRepository(ref.watch(dioProvider));
});

final adminCategoriesProvider = FutureProvider<List<EventCategory>>((ref) {
  return ref.watch(adminCategoryRepositoryProvider).getCategories();
});
