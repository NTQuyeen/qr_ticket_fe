import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/ticket_type.dart';
import '../../data/repositories/ticket_repository.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository(ref.watch(dioProvider));
});

final eventTicketTypesProvider = FutureProvider.family<List<TicketType>, int>((
  ref,
  eventId,
) {
  final repository = ref.watch(ticketRepositoryProvider);

  return repository.getTicketTypes(eventId);
});

final organizerEventTicketTypesProvider =
    FutureProvider.family<List<TicketType>, int>((ref, eventId) {
      final repository = ref.watch(ticketRepositoryProvider);
      return repository.getOrganizerTicketTypes(eventId);
    });
