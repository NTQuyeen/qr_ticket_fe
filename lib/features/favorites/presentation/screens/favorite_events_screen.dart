import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../events/data/models/event.dart';
import '../../../events/presentation/widgets/event_card.dart';
import '../providers/favorite_providers.dart';

class FavoriteEventsScreen extends ConsumerWidget {
  const FavoriteEventsScreen({super.key, this.onExplorePressed});

  final VoidCallback? onExplorePressed;

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    Event event,
  ) async {
    try {
      final isNowFavorite = await ref
          .read(favoriteEventsProvider.notifier)
          .toggleFavorite(event);

      if (!context.mounted || isNowFavorite == null) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isNowFavorite
                  ? 'Đã thêm vào danh sách yêu thích.'
                  : 'Đã bỏ khỏi danh sách yêu thích.',
            ),
          ),
        );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sự kiện yêu thích'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () {
              ref.invalidate(favoriteEventsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: favoritesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Không thể tải danh sách sự kiện yêu thích.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(favoriteEventsProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
        data: (events) {
          if (events.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(favoriteEventsProvider);
                await ref.read(favoriteEventsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 160),
                  const Icon(Icons.favorite_border, size: 56),
                  const SizedBox(height: 16),
                  const Center(child: Text('Bạn chưa yêu thích sự kiện nào.')),
                  const SizedBox(height: 12),
                  Center(
                    child: FilledButton(
                      onPressed:
                          onExplorePressed ?? () => context.go('/events'),
                      child: const Text('Khám phá'),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(favoriteEventsProvider);
              await ref.read(favoriteEventsProvider.future);
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return EventCard(
                  event: event,
                  isFavorite: true,
                  onToggleFavorite: () => _toggleFavorite(context, ref, event),
                  onTap: () => context.push('/events/${event.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
