import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/event_providers.dart';
import '../widgets/event_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/event.dart';
import '../../../favorites/presentation/providers/favorite_providers.dart';

class EventListScreen extends ConsumerStatefulWidget {
  const EventListScreen({super.key});

  @override
  ConsumerState<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends ConsumerState<EventListScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  String _keyword = '';
  int? _selectedCategoryId;
  String _selectedTimeFilter = 'ALL';
  String _selectedPriceType = 'ALL';
  String _selectedSortBy = 'START_TIME_ASC';

  EventFilter get _currentFilter => EventFilter(
    keyword: _keyword,
    categoryId: _selectedCategoryId,
    timeFilter: _selectedTimeFilter,
    priceType: _selectedPriceType,
    sortBy: _selectedSortBy,
  );
  bool get _hasActiveFilter =>
      _keyword.isNotEmpty ||
      _selectedCategoryId != null ||
      _selectedTimeFilter != 'ALL' ||
      _selectedPriceType != 'ALL' ||
      _selectedSortBy != 'START_TIME_ASC';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final trimmed = value.trim();
      if (trimmed != _keyword) {
        setState(() {
          _keyword = trimmed;
        });
      }
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _keyword = '';
    });
  }

  void _clearAllFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _keyword = '';
      _selectedCategoryId = null;
      _selectedTimeFilter = 'ALL';
      _selectedPriceType = 'ALL';
      _selectedSortBy = 'START_TIME_ASC';
    });
  }

  void _selectCategory(int? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    setState(() {
      _selectedCategoryId = categoryId;
    });
  }

  Future<void> _refresh() async {
    final filter = _currentFilter;
    ref.invalidate(eventCategoriesProvider);
    ref.invalidate(filteredEventsProvider(filter));
    await ref.read(filteredEventsProvider(filter).future);
    ref.invalidate(favoriteEventsProvider);
  }

  Future<void> _toggleFavorite(Event event) async {
    try {
      final isNowFavorite = await ref
          .read(favoriteEventsProvider.notifier)
          .toggleFavorite(event);

      if (!mounted || isNowFavorite == null) return;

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
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(authProvider.notifier).logout();
      if (!context.mounted) return;
      final authState = ref.read(authProvider);
      if (authState.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng xuất thất bại. Vui lòng thử lại.'),
          ),
        );
        return;
      }
      context.go('/login');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng xuất thất bại. Vui lòng thử lại.')),
      );
    }
  }

  String _timeFilterLabel(String value) {
    switch (value) {
      case 'TODAY':
        return 'Hôm nay';
      case 'THIS_WEEK':
        return 'Tuần này';
      case 'UPCOMING':
        return 'Sắp diễn ra';
      default:
        return 'Thời gian';
    }
  }

  String _priceTypeLabel(String value) {
    switch (value) {
      case 'FREE':
        return 'Miễn phí';
      case 'PAID':
        return 'Trả phí';
      default:
        return 'Giá vé';
    }
  }

  String _sortByLabel(String value) {
    switch (value) {
      case 'NEWEST':
        return 'Mới nhất';
      case 'START_TIME_DESC':
        return 'Diễn ra muộn nhất';
      default:
        return 'Sắp diễn ra';
    }
  }

  Widget _buildAdvancedFilterBar(BuildContext context) {
    final activeBg = Theme.of(context).colorScheme.secondaryContainer;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // Lọc theo thời gian
          PopupMenuButton<String>(
            initialValue: _selectedTimeFilter,
            onSelected: (value) {
              setState(() => _selectedTimeFilter = value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'ALL', child: Text('Tất cả thời gian')),
              PopupMenuItem(value: 'TODAY', child: Text('Hôm nay')),
              PopupMenuItem(value: 'THIS_WEEK', child: Text('Tuần này')),
              PopupMenuItem(value: 'UPCOMING', child: Text('Sắp diễn ra')),
            ],
            child: Chip(
              avatar: const Icon(Icons.schedule, size: 18),
              label: Text(_timeFilterLabel(_selectedTimeFilter)),
              backgroundColor: _selectedTimeFilter != 'ALL' ? activeBg : null,
            ),
          ),
          const SizedBox(width: 8),

          // Lọc theo loại giá
          PopupMenuButton<String>(
            initialValue: _selectedPriceType,
            onSelected: (value) {
              setState(() => _selectedPriceType = value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'ALL', child: Text('Tất cả mức giá')),
              PopupMenuItem(value: 'FREE', child: Text('Miễn phí')),
              PopupMenuItem(value: 'PAID', child: Text('Trả phí')),
            ],
            child: Chip(
              avatar: const Icon(Icons.sell_outlined, size: 18),
              label: Text(_priceTypeLabel(_selectedPriceType)),
              backgroundColor: _selectedPriceType != 'ALL' ? activeBg : null,
            ),
          ),
          const SizedBox(width: 8),

          // Sắp xếp
          PopupMenuButton<String>(
            initialValue: _selectedSortBy,
            onSelected: (value) {
              setState(() => _selectedSortBy = value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'START_TIME_ASC',
                child: Text('Sắp diễn ra nhất'),
              ),
              PopupMenuItem(value: 'NEWEST', child: Text('Mới nhất')),
              PopupMenuItem(
                value: 'START_TIME_DESC',
                child: Text('Diễn ra muộn nhất'),
              ),
            ],
            child: Chip(
              avatar: const Icon(Icons.sort, size: 18),
              label: Text(_sortByLabel(_selectedSortBy)),
              backgroundColor: _selectedSortBy != 'START_TIME_ASC'
                  ? activeBg
                  : null,
            ),
          ),

          if (_hasActiveFilter) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: _clearAllFilters,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: const Text('Đặt lại'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = _currentFilter;
    final eventsAsync = ref.watch(filteredEventsProvider(filter));
    final categoriesAsync = ref.watch(eventCategoriesProvider);
    final authState = ref.watch(authProvider);
    final isLoggedIn = authState.value != null;
    final isParticipant = authState.value?.role.toUpperCase() == 'PARTICIPANT';
    final favoriteEvents = isParticipant
        ? (ref.watch(favoriteEventsProvider).value ?? const <Event>[])
        : const <Event>[];
    final favoriteIds = favoriteEvents.map((e) => e.id).toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khám Phá Sự Kiện'),
        actions: [
          IconButton(
            tooltip: 'Tải Lại',
            onPressed: () {
              ref.invalidate(eventCategoriesProvider);
              ref.invalidate(filteredEventsProvider(filter));
              ref.invalidate(favoriteEventsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
          if (isLoggedIn) ...[
            if (!isParticipant)
              IconButton(
                tooltip: 'Hồ sơ cá nhân',
                icon: const Icon(Icons.person_outline),
                onPressed: () => context.push('/profile'),
              ),
            IconButton(
              tooltip: 'Đăng xuất',
              icon: const Icon(Icons.logout),
              onPressed: () => _handleLogout(context),
            ),
          ] else
            // Nút đăng nhập (hiển thị nếu đang ở chế độ khách vãng lai)
            IconButton(
              tooltip: 'Đăng nhập',
              icon: const Icon(Icons.login),
              onPressed: () => context.push('/login'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Ô tìm kiếm theo tên sự kiện hoặc địa điểm
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên sự kiện hoặc địa điểm...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Xóa tìm kiếm',
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                );
              },
            ),
          ),

          // Thanh chọn danh mục cuộn ngang
          categoriesAsync.when(
            loading: () => const SizedBox(height: 44),
            error: (_, _) => const SizedBox.shrink(),
            data: (categories) {
              if (categories.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('Tất cả'),
                        selected: _selectedCategoryId == null,
                        onSelected: (_) => _selectCategory(null),
                      ),
                    ),
                    ...categories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category.name),
                          selected: _selectedCategoryId == category.id,
                          onSelected: (_) => _selectCategory(category.id),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          _buildAdvancedFilterBar(context),
          const SizedBox(height: 4),

          // Danh sách sự kiện
          Expanded(
            child: eventsAsync.when(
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
                        'Không thể tải danh sách sự kiện',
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
                          ref.invalidate(filteredEventsProvider(filter));
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử Lại'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (events) {
                if (events.isEmpty) {
                  final hasFilter = _hasActiveFilter;
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 140),
                        const Icon(Icons.event_busy, size: 56),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            hasFilter
                                ? 'Không tìm thấy sự kiện phù hợp.'
                                : 'Hiện chưa có sự kiện nào.',
                          ),
                        ),
                        if (hasFilter) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: _clearAllFilters,
                              child: const Text('Xóa bộ lọc'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];

                      return EventCard(
                        event: event,
                        isFavorite:
                            isParticipant && favoriteIds.contains(event.id),
                        onToggleFavorite: isParticipant
                            ? () => _toggleFavorite(event)
                            : null,
                        onTap: () {
                          context.push('/events/${event.id}');
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
