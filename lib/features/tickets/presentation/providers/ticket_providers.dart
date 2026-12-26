import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/models/ticket_type.dart';
import '../../data/repositories/ticket_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/data/models/booking_response.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository(ref.watch(dioProvider));
});

final eventTicketTypesProvider = FutureProvider.autoDispose
    .family<List<TicketType>, int>((ref, eventId) {
      final repository = ref.watch(ticketRepositoryProvider);

      return repository.getTicketTypes(eventId);
    });

final organizerEventTicketTypesProvider = FutureProvider.autoDispose
    .family<List<TicketType>, int>((ref, eventId) async {
      final userId = ref.watch(
        authProvider.select((auth) => auth.value?.userId),
      );
      if (userId == null) {
        return const [];
      }
      final repository = ref.watch(ticketRepositoryProvider);
      return repository.getOrganizerTicketTypes(eventId);
    });
    
final myTicketsProvider = FutureProvider.autoDispose<List<TicketResponse>>((
  ref,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.userId));
  if (userId == null) {
    return const [];
  }
  final repository = ref.watch(ticketRepositoryProvider);
  return repository.getMyTickets();
});
