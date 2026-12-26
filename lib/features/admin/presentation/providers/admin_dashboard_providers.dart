import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/admin_dashboard.dart';
import '../../data/repositories/admin_dashboard_repository.dart';

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>((
  ref,
) {
  return AdminDashboardRepository(ref.watch(dioProvider));
});

final adminDashboardProvider = FutureProvider.autoDispose<AdminDashboard>((
  ref,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    throw const ApiException('Bạn chưa đăng nhập.');
  }
  return ref.watch(adminDashboardRepositoryProvider).getDashboard();
});
