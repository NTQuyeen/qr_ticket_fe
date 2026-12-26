import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/admin_participant.dart';
import '../../data/repositories/admin_participant_repository.dart';

final adminParticipantRepositoryProvider = Provider<AdminParticipantRepository>(
  (ref) {
    return AdminParticipantRepository(ref.watch(dioProvider));
  },
);

final adminParticipantsProvider =
    FutureProvider.autoDispose<List<AdminParticipant>>((ref) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        return const [];
      }
      return ref.watch(adminParticipantRepositoryProvider).getParticipants();
    });
