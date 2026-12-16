import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/admin_dashboard.dart';
import '../../data/repositories/admin_dashboard_repository.dart';

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>((
  ref,
) {
  return AdminDashboardRepository(ref.watch(dioProvider));
});

final adminDashboardProvider = FutureProvider<AdminDashboard>((ref) {
  return ref.watch(adminDashboardRepositoryProvider).getDashboard();
});
