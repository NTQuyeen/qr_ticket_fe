import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ProfileRepository(dio);
});

final profileProvider = FutureProvider.autoDispose<UserProfile>((ref) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    throw const ApiException('Bạn chưa đăng nhập.');
  }
  final repository = ref.watch(profileRepositoryProvider);
  return repository.getProfile();
});
