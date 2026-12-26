import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../bookings/data/models/booking_request.dart';
import '../../../bookings/data/models/booking_response.dart';
import '../../../bookings/presentation/providers/booking_providers.dart';
import '../providers/event_providers.dart';

import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../../../tickets/presentation/widgets/ticket_selection_section.dart';

import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

import '../../../tickets/presentation/widgets/organizer_ticket_type_card.dart';

import '../../data/models/event.dart';
import '../../../favorites/presentation/providers/favorite_providers.dart';
import '../../../../core/config/app_config.dart';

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

    return '$hour:$minute - $day/$month/$year';
  }

  Future<void> _createBooking() async {
    if (_isBooking) return;
    // FIX LỖI LOGIC 2: Kiểm tra người dùng đã đăng nhập chưa
    final authState = ref.read(authProvider);
    if (authState.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để đặt vé.')),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất một vé.')),
      );
      return;
    }
    setState(() => _isBooking = true);
    try {
      final request = BookingRequest(items: items);
      final createBooking = ref.read(createBookingProvider);
      final BookingResponse booking = await createBooking(request);
      if (!mounted) return;

      // FIX LỖI LOGIC 1: Làm mới kho vé trên màn hình & reset số lượng đã chọn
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể đặt vé: $error')));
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

    final currentEvent = eventAsync.value;
    final isFavorite = favoriteIds.contains(widget.eventId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sự kiện'),
        actions: [
          if (isParticipant && currentEvent != null)
            IconButton(
              tooltip: isFavorite ? 'Bỏ yêu thích' : 'Thêm vào yêu thích',
              onPressed: () => _toggleFavorite(currentEvent),
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
            ),
        ],
      ),
      body: eventAsync.when(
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
                  'Không thể tải chi tiết sự kiện.',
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
                FilledButton(
                  onPressed: () {
                    ref.invalidate(
                      isOrganizer
                          ? organizerEventDetailProvider(widget.eventId)
                          : eventDetailProvider(widget.eventId),
                    );
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
        data: (event) {
          final theme = Theme.of(context);
          final resolvedImageUrl = AppConfig.resolveImageUrl(event.imageUrl);
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              if (resolvedImageUrl != null)
                Image.network(
                  resolvedImageUrl,
                  width: double.infinity,
                  height: 240,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: theme.colorScheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 56,
                      ),
                    );
                  },
                )
              else
                Container(
                  height: 180,
                  color: theme.colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: const Icon(Icons.event, size: 56),
                ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Địa điểm',
                      value: event.location,
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Bắt đầu',
                      value: _formatDateTime(event.startTime),
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                      icon: Icons.event_available_outlined,
                      label: 'Kết thúc',
                      value: _formatDateTime(event.endTime),
                    ),
                    if (event.categoryName != null &&
                        event.categoryName!.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _InfoRow(
                        icon: Icons.category_outlined,
                        label: 'Danh mục',
                        value: event.categoryName!,
                      ),
                    ],
                    if (event.organizerName != null &&
                        event.organizerName!.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: 'Ban tổ chức',
                        value: event.organizerName!,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Mô tả sự kiện',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.description?.trim().isNotEmpty == true
                          ? event.description!
                          : 'Chưa có mô tả cho sự kiện này.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Các loại vé',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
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
                      error: (error, stackTrace) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Text('Không thể tải danh sách loại vé'),
                              const SizedBox(height: 8),
                              Text(
                                error.toString(),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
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
                      ),
                      data: (ticketTypes) {
                        if (ticketTypes.isEmpty) {
                          return const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Sự kiện hiện chưa có loại vé'),
                            ),
                          );
                        }
                        if (isOrganizer) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (event.status.toUpperCase() != 'DRAFT')
                                Card(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  child: const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.lock_outline),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Sự kiện đã được công bố hoặc đã hủy. '
                                            'Thông tin sự kiện và các loại vé không thể chỉnh sửa.',
                                          ),
                                        ),
                                      ],
                                    ),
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
                              Card(
                                color: Colors.blue.shade50,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.admin_panel_settings,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Chế độ ban tổ chức',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Bạn đang xem sự kiện với tư cách Ban tổ chức. '
                                      'Tài khoản này dùng để quản lý sự kiện và soát vé, '
                                      'không dùng để mua vé.',
                                    ),
                                    const SizedBox(height: 14),
                                    FilledButton.tonalIcon(
                                      onPressed: () {
                                        context.push(
                                          '/organizer/events/${widget.eventId}/check-ins',
                                        );
                                      },
                                      icon: const Icon(Icons.history),
                                      label: const Text('Xem lịch sử Check-in'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TicketSelectionSection(
                              ticketTypes: ticketTypes,
                              selectedQuantities: _selectedQuantities,
                              onSelectionChanged: (quantities) {
                                _selectedQuantities = quantities;
                              },
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: _isBooking ? null : _createBooking,
                              icon: _isBooking
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.confirmation_num),
                              label: Text(
                                _isBooking ? 'Đang đặt vé...' : 'Đặt vé ngay',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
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
        Icon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}
