import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/data/models/booking_request.dart';
import '../../../bookings/data/models/booking_response.dart';
import '../../../bookings/presentation/providers/booking_providers.dart';
import '../../../favorites/presentation/providers/favorite_providers.dart';
import '../../../tickets/data/models/ticket_type.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../../../tickets/presentation/widgets/organizer_ticket_type_card.dart';
import '../../../tickets/presentation/widgets/ticket_selection_section.dart';
import '../../data/models/event.dart';
import '../providers/event_providers.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final int eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  Map<int, int> _selectedQuantities = {};
  bool _isBooking = false;

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute • $day/$month/$year';
  }

  String _formatPrice(num price) {
    final value = price.toStringAsFixed(0);
    return '${value.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')} đ';
  }

  int _calculateTotalQuantity() {
    return _selectedQuantities.values.fold(0, (sum, qty) => sum + qty);
  }

  double _calculateTotalPrice(List<TicketType> ticketTypes) {
    double total = 0;
    for (final ticket in ticketTypes) {
      final qty = _selectedQuantities[ticket.id] ?? 0;
      total += ticket.price * qty;
    }
    return total;
  }

  Future<void> _createBooking() async {
    if (_isBooking) return;
    final authState = ref.read(authProvider);
    if (authState.value == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Vui lòng đăng nhập để đặt vé.'),
          ),
        );
      context.push('/login');
      return;
    }
    final items = _selectedQuantities.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) => BookingItemRequest(
            ticketTypeId: entry.key,
            quantity: entry.value,
          ),
        )
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Vui lòng chọn ít nhất một vé.'),
          ),
        );
      return;
    }
    setState(() => _isBooking = true);
    try {
      final request = BookingRequest(items: items);
      final createBooking = ref.read(createBookingProvider);
      final BookingResponse booking = await createBooking(request);
      if (!mounted) return;

      ref.invalidate(eventTicketTypesProvider(widget.eventId));
      ref.invalidate(myBookingsProvider);
      ref.invalidate(myTicketsProvider);
      setState(() {
        _selectedQuantities = {};
      });
      if (booking.isPending) {
        context.push('/payment', extra: booking);
      } else {
        context.push('/booking-result', extra: booking);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text(error.message),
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
            content: Text('Không thể đặt vé: $error'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isBooking = false);
      }
    }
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

  Widget _buildFallbackHero() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.event_rounded,
        size: 64,
        color: Colors.white.withValues(alpha: 0.35),
      ),
    );
  }

  Widget _buildStickyBookingBar(List<TicketType> ticketTypes) {
    final totalQuantity = _calculateTotalQuantity();
    final totalPrice = _calculateTotalPrice(ticketTypes);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      totalQuantity > 0
                          ? 'Tổng cộng ($totalQuantity vé)'
                          : 'Chưa chọn vé',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      totalQuantity > 0
                          ? (totalPrice <= 0
                                ? 'Miễn phí'
                                : _formatPrice(totalPrice))
                          : 'Chọn vé ở trên',
                      style: TextStyle(
                        fontSize: totalQuantity > 0 ? 18 : 14,
                        fontWeight: FontWeight.w800,
                        color: totalQuantity > 0
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _isBooking ? null : _createBooking,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(156, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isBooking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.confirmation_number_rounded, size: 18),
                label: Text(
                  _isBooking ? 'Đang đặt...' : 'Đặt vé ngay',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final role = authState.value?.role.toUpperCase();
    final isOrganizer = role == 'ORGANIZER';
    final isParticipant = role == 'PARTICIPANT';
    final favoriteEvents = isParticipant
        ? (ref.watch(favoriteEventsProvider).value ?? const <Event>[])
        : const <Event>[];
    final favoriteIds = favoriteEvents.map((e) => e.id).toSet();

    final eventAsync = isOrganizer
        ? ref.watch(organizerEventDetailProvider(widget.eventId))
        : ref.watch(eventDetailProvider(widget.eventId));
    final ticketTypesAsync = isOrganizer
        ? ref.watch(organizerEventTicketTypesProvider(widget.eventId))
        : ref.watch(eventTicketTypesProvider(widget.eventId));

    final isFavorite = favoriteIds.contains(widget.eventId);
    final ticketTypesValue = ticketTypesAsync.value;
    final showStickyBar =
        !isOrganizer &&
        eventAsync.hasValue &&
        ticketTypesValue != null &&
        ticketTypesValue.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: showStickyBar
          ? _buildStickyBookingBar(ticketTypesValue)
          : null,
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Scaffold(
          appBar: AppBar(title: const Text('Chi tiết sự kiện')),
          body: AppErrorState(
            title: 'Không thể tải chi tiết sự kiện',
            message: error.toString(),
            onRetry: () {
              ref.invalidate(
                isOrganizer
                    ? organizerEventDetailProvider(widget.eventId)
                    : eventDetailProvider(widget.eventId),
              );
            },
          ),
        ),
        data: (event) {
          final theme = Theme.of(context);
          final resolvedImageUrl = AppConfig.resolveImageUrl(event.imageUrl);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.42),
                    child: IconButton(
                      tooltip: 'Quay lại',
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
                actions: [
                  if (isParticipant)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.42),
                        child: IconButton(
                          tooltip: isFavorite
                              ? 'Bỏ yêu thích'
                              : 'Thêm vào yêu thích',
                          onPressed: () => _toggleFavorite(event),
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorite ? AppColors.error : Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (resolvedImageUrl != null)
                        Image.network(
                          resolvedImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildFallbackHero(),
                        )
                      else
                        _buildFallbackHero(),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.55),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (event.categoryName != null &&
                          event.categoryName!.trim().isNotEmpty) ...[
                        StatusBadge(
                          label: event.categoryName!,
                          foregroundColor: AppColors.primary,
                          backgroundColor: AppColors.primarySoft,
                          icon: Icons.local_activity_outlined,
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        event.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Event info summary card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.calendar_month_outlined,
                              label: 'Thời gian',
                              value:
                                  '${_formatDateTime(event.startTime)}\nđến ${_formatDateTime(event.endTime)}',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                height: 1,
                                color: AppColors.border,
                              ),
                            ),
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Địa điểm',
                              value: event.location,
                            ),
                            if (event.organizerName != null &&
                                event.organizerName!.trim().isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                              ),
                              _InfoRow(
                                icon: Icons.business_outlined,
                                label: 'Ban tổ chức',
                                value: event.organizerName!,
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      Text(
                        'Mô tả sự kiện',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          event.description?.trim().isNotEmpty == true
                              ? event.description!
                              : 'Chưa có mô tả cho sự kiện này.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 14.5,
                            height: 1.55,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      Text(
                        isOrganizer ? 'Các loại vé' : 'Chọn loại vé',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ticketTypesAsync.when(
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (error, stackTrace) => Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Không thể tải danh sách loại vé',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                error.toString(),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () {
                                  ref.invalidate(
                                    isOrganizer
                                        ? organizerEventTicketTypesProvider(
                                            widget.eventId,
                                          )
                                        : eventTicketTypesProvider(
                                            widget.eventId,
                                          ),
                                  );
                                },
                                child: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        ),
                        data: (ticketTypes) {
                          if (ticketTypes.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Text(
                                'Sự kiện hiện chưa mở bán loại vé nào.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          }
                          if (isOrganizer) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (event.status.toUpperCase() != 'DRAFT')
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: const Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.lock_outline_rounded,
                                          color: AppColors.textSecondary,
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Sự kiện đã được công bố hoặc đã hủy. '
                                            'Thông tin sự kiện và các loại vé không thể chỉnh sửa.',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ...ticketTypes.map(
                                  (ticketType) => OrganizerTicketTypeCard(
                                    eventId: widget.eventId,
                                    ticketType: ticketType,
                                    isEditable:
                                        event.status.toUpperCase() == 'DRAFT',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(
                                            Icons.admin_panel_settings_rounded,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Chế độ ban tổ chức',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Bạn đang xem sự kiện với tư cách Ban tổ chức. '
                                        'Tài khoản này dùng để quản lý sự kiện và soát vé, '
                                        'không dùng để mua vé.',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      FilledButton.tonalIcon(
                                        onPressed: () {
                                          context.push(
                                            '/organizer/events/${widget.eventId}/check-ins',
                                          );
                                        },
                                        icon: const Icon(Icons.history_rounded),
                                        label: const Text(
                                          'Xem lịch sử Check-in',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }

                          return TicketSelectionSection(
                            ticketTypes: ticketTypes,
                            selectedQuantities: _selectedQuantities,
                            showTitle: false,
                            showSummaryCard: false,
                            onSelectionChanged: (quantities) {
                              setState(() {
                                _selectedQuantities = quantities;
                              });
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
