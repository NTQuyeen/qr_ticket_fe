import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../events/data/models/event.dart';
import '../../data/repositories/favorite_repository.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return FavoriteRepository(dio);
});

final favoriteEventsProvider =
    AsyncNotifierProvider<FavoriteEventsNotifier, List<Event>>(
      FavoriteEventsNotifier.new,
    );

class FavoriteEventsNotifier extends AsyncNotifier<List<Event>> {
  final Set<int> _pendingEventIds = {};

  @override
  Future<List<Event>> build() async {
    final authState = ref.watch(authProvider);
    final user = authState.value;

    if (user == null || user.role.toUpperCase() != 'PARTICIPANT') {
      return const [];
    }
    final repository = ref.watch(favoriteRepositoryProvider);
    return repository.getFavorites();
  }

  Future<bool?> toggleFavorite(Event event) async {
    if (_pendingEventIds.contains(event.id)) {
      return null;
    }
    _pendingEventIds.add(event.id);
    try {
      final repository = ref.read(favoriteRepositoryProvider);
      final currentList = state.value ?? const <Event>[];
      final alreadyFavorite = currentList.any((item) => item.id == event.id);

      if (alreadyFavorite) {
        await repository.removeFavorite(event.id);
        if (!ref.mounted) return null;
        state = AsyncData(
          currentList.where((item) => item.id != event.id).toList(),
        );
        return false;
      } else {
        await repository.addFavorite(event.id);
        if (!ref.mounted) return null;
        state = AsyncData([event, ...currentList]);
        return true;
      }
    } finally {
      _pendingEventIds.remove(event.id);
    }
  }
}

final favoriteEventIdsProvider = Provider<Set<int>>((ref) {
  final favoritesAsync = ref.watch(favoriteEventsProvider);
  final events = favoritesAsync.value ?? const <Event>[];
  return events.map((event) => event.id).toSet();
});
