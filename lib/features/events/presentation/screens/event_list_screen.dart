import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../favorites/presentation/providers/favorite_providers.dart';
import '../../data/models/event.dart';
import '../providers/event_providers.dart';
import '../widgets/event_card.dart';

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

  int get _advancedFilterCount {
    var count = 0;
    if (_selectedTimeFilter != 'ALL') count++;
    if (_selectedPriceType != 'ALL') count++;
    if (_selectedSortBy != 'START_TIME_ASC') count++;
    return count;
  }

  bool get _hasActiveFilter =>
      _keyword.isNotEmpty ||
      _selectedCategoryId != null ||
      _advancedFilterCount > 0;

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
            behavior: SnackBarBehavior.floating,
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
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text(error.toString()),
          ),
        );
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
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
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text('Đăng xuất thất bại. Vui lòng thử lại.'),
          ),
        );
        return;
      }
      context.go('/login');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
          content: Text('Đăng xuất thất bại. Vui lòng thử lại.'),
        ),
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
        return 'Tất cả thời gian';
    }
  }

  String _priceTypeLabel(String value) {
    switch (value) {
      case 'FREE':
        return 'Miễn phí';
      case 'PAID':
        return 'Trả phí';
      default:
        return 'Tất cả mức giá';
    }
  }

  String _sortByLabel(String value) {
    switch (value) {
      case 'NEWEST':
        return 'Mới nhất';
      case 'START_TIME_DESC':
        return 'Diễn ra muộn nhất';
      default:
        return 'Sắp diễn ra nhất';
    }
  }

  Future<void> _showFilterBottomSheet() async {
    String tempTime = _selectedTimeFilter;
    String tempPrice = _selectedPriceType;
    String tempSort = _selectedSortBy;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Bộ lọc & Sắp xếp',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempTime = 'ALL';
                              tempPrice = 'ALL';
                              tempSort = 'START_TIME_ASC';
                            });
                          },
                          child: const Text('Đặt lại'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Thời gian',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in const [
                          ('ALL', 'Tất cả'),
                          ('TODAY', 'Hôm nay'),
                          ('THIS_WEEK', 'Tuần này'),
                          ('UPCOMING', 'Sắp diễn ra'),
                        ])
                          ChoiceChip(
                            label: Text(option.$2),
                            selected: tempTime == option.$1,
                            onSelected: (_) {
                              setSheetState(() => tempTime = option.$1);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Mức giá',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in const [
                          ('ALL', 'Tất cả'),
                          ('FREE', 'Miễn phí'),
                          ('PAID', 'Trả phí'),
                        ])
                          ChoiceChip(
                            label: Text(option.$2),
                            selected: tempPrice == option.$1,
                            onSelected: (_) {
                              setSheetState(() => tempPrice = option.$1);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sắp xếp theo',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in const [
                          ('START_TIME_ASC', 'Sắp diễn ra nhất'),
                          ('NEWEST', 'Mới nhất'),
                          ('START_TIME_DESC', 'Diễn ra muộn nhất'),
                        ])
                          ChoiceChip(
                            label: Text(option.$2),
                            selected: tempSort == option.$1,
                            onSelected: (_) {
                              setSheetState(() => tempSort = option.$1);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _selectedTimeFilter = tempTime;
                          _selectedPriceType = tempPrice;
                          _selectedSortBy = tempSort;
                        });
                        Navigator.pop(sheetContext);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Áp dụng bộ lọc',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveFilterChips() {
    if (_advancedFilterCount == 0) return const SizedBox.shrink();

    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (_selectedTimeFilter != 'ALL')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text(_timeFilterLabel(_selectedTimeFilter)),
                onDeleted: () => setState(() => _selectedTimeFilter = 'ALL'),
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.primarySoft,
                labelStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                deleteIconColor: AppColors.primary,
                side: BorderSide.none,
              ),
            ),
          if (_selectedPriceType != 'ALL')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text(_priceTypeLabel(_selectedPriceType)),
                onDeleted: () => setState(() => _selectedPriceType = 'ALL'),
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.primarySoft,
                labelStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                deleteIconColor: AppColors.primary,
                side: BorderSide.none,
              ),
            ),
          if (_selectedSortBy != 'START_TIME_ASC')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InputChip(
                label: Text(_sortByLabel(_selectedSortBy)),
                onDeleted: () =>
                    setState(() => _selectedSortBy = 'START_TIME_ASC'),
                visualDensity: VisualDensity.compact,
                backgroundColor: AppColors.primarySoft,
                labelStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                deleteIconColor: AppColors.primary,
                side: BorderSide.none,
              ),
            ),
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
    final filterCount = _advancedFilterCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Khám phá sự kiện',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () {
              ref.invalidate(eventCategoriesProvider);
              ref.invalidate(filteredEventsProvider(filter));
              ref.invalidate(favoriteEventsProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (isLoggedIn) ...[
            if (!isParticipant)
              IconButton(
                tooltip: 'Hồ sơ cá nhân',
                icon: const Icon(Icons.person_outline_rounded),
                onPressed: () => context.push('/profile'),
              ),
            IconButton(
              tooltip: 'Đăng xuất',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _handleLogout(context),
            ),
          ] else
            IconButton(
              tooltip: 'Đăng nhập',
              icon: const Icon(Icons.login_rounded),
              onPressed: () => context.push('/login'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar + Filter modal button in one compact row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      return TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Tìm sự kiện hoặc địa điểm...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          suffixIcon: value.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Xóa tìm kiếm',
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: _clearSearch,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: filterCount > 0
                      ? 'Mở bộ lọc, đang bật $filterCount bộ lọc'
                      : 'Mở bộ lọc sự kiện',
                  child: Material(
                    color: filterCount > 0
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _showFilterBottomSheet,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: filterCount > 0
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Tooltip(
                              message: 'Bộ lọc & Sắp xếp',
                              child: Icon(
                                Icons.tune_rounded,
                                color: filterCount > 0
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                            if (filterCount > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$filterCount',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Category chips bar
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
                      child: _buildCategoryChip(
                        label: 'Tất cả',
                        selected: _selectedCategoryId == null,
                        onSelected: () => _selectCategory(null),
                      ),
                    ),
                    ...categories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildCategoryChip(
                          label: category.name,
                          selected: _selectedCategoryId == category.id,
                          onSelected: () => _selectCategory(category.id),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Removable chips for active advanced filters (only visible when active)
          if (filterCount > 0) ...[
            const SizedBox(height: 6),
            _buildActiveFilterChips(),
          ],
          const SizedBox(height: 4),

          // Event list
          Expanded(
            child: eventsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => AppErrorState(
                title: 'Không thể tải danh sách sự kiện',
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(filteredEventsProvider(filter));
                },
              ),
              data: (events) {
                if (events.isEmpty) {
                  final hasFilter = _hasActiveFilter;
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 56),
                        AppEmptyState(
                          icon: hasFilter
                              ? Icons.search_off_rounded
                              : Icons.event_busy_rounded,
                          title: hasFilter
                              ? 'Không tìm thấy sự kiện phù hợp'
                              : 'Hiện chưa có sự kiện nào',
                          subtitle: hasFilter
                              ? 'Thử đổi từ khóa hoặc đặt lại bộ lọc để xem thêm sự kiện.'
                              : 'Kéo xuống để tải lại khi có sự kiện mới được mở bán.',
                          actionLabel: hasFilter ? 'Đặt lại bộ lọc' : null,
                          onAction: hasFilter ? _clearAllFilters : null,
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 4, bottom: 24),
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

  Widget _buildCategoryChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      onSelected: (_) => onSelected(),
    );
  }
}
