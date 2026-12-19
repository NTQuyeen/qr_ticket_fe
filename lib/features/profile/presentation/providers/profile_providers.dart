import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ProfileRepository(dio);
});

final profileProvider = FutureProvider.autoDispose<UserProfile>((ref) async {
  ref.watch(authProvider.select((auth) => auth.value?.userId));
  final repository = ref.watch(profileRepositoryProvider);
  return repository.getProfile();
});
