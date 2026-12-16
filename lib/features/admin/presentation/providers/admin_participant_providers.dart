import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/admin_participant.dart';
import '../../data/repositories/admin_participant_repository.dart';

final adminParticipantRepositoryProvider = Provider<AdminParticipantRepository>(
  (ref) {
    return AdminParticipantRepository(ref.watch(dioProvider));
  },
);

final adminParticipantsProvider = FutureProvider<List<AdminParticipant>>((ref) {
  return ref.watch(adminParticipantRepositoryProvider).getParticipants();
});
