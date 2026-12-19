import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../events/data/models/event.dart';
import '../providers/admin_event_providers.dart';
import '../../../../core/network/api_exception.dart';
import '../providers/admin_dashboard_providers.dart';

class AdminEventManagementScreen extends ConsumerStatefulWidget {
  const AdminEventManagementScreen({super.key});

  @override
  ConsumerState<AdminEventManagementScreen> createState() =>
      _AdminEventManagementScreenState();
}

class _AdminEventManagementScreenState
    extends ConsumerState<AdminEventManagementScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedStatus = 'ALL';
  bool _isCancelling = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(adminEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sự kiện'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(adminEventsProvider);
            },
          ),
        ],
      ),

      body: Column(
        children: [
          _buildSearchField(),

          _buildStatusFilter(),

          Expanded(
            child: eventsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),

              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Không thể tải danh sách sự kiện.'),

                      const SizedBox(height: 8),

                      Text(error.toString(), textAlign: TextAlign.center),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(adminEventsProvider);
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ),

              data: (events) {
                return _buildEventList(events);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Thanh tìm kiếm
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,

        decoration: InputDecoration(
          hintText: 'Tìm theo tên hoặc địa điểm',
          prefixIcon: const Icon(Icons.search),

          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),

          border: const OutlineInputBorder(),
        ),

        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim().toLowerCase();
          });
        },
      ),
    );
  }

  // Bộ lọc trạng thái
  Widget _buildStatusFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedStatus,

        decoration: const InputDecoration(
          labelText: 'Lọc theo trạng thái',
          border: OutlineInputBorder(),
        ),

        items: const [
          DropdownMenuItem(value: 'ALL', child: Text('Tất cả trạng thái')),
          DropdownMenuItem(value: 'DRAFT', child: Text('Bản nháp')),
          DropdownMenuItem(value: 'PUBLISHED', child: Text('Đã xuất bản')),
          DropdownMenuItem(value: 'CANCELLED', child: Text('Đã hủy')),
          DropdownMenuItem(value: 'COMPLETED', child: Text('Đã kết thúc')),
        ],

        onChanged: (value) {
          if (value == null) return;

          setState(() {
            _selectedStatus = value;
          });
        },
      ),
    );
  }

  // Danh sách sự kiện
  Widget _buildEventList(List<Event> events) {
    final filteredEvents = events.where((event) {
      final matchesSearch =
          event.title.toLowerCase().contains(_searchQuery) ||
          event.location.toLowerCase().contains(_searchQuery) ||
          (event.organizerName ?? '').toLowerCase().contains(_searchQuery);

      final matchesStatus =
          _selectedStatus == 'ALL' || event.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    if (filteredEvents.isEmpty) {
      return const Center(child: Text('Không tìm thấy sự kiện phù hợp.'));
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminEventsProvider);
        await ref.read(adminEventsProvider.future);
      },

      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredEvents.length,

        itemBuilder: (context, index) {
          final event = filteredEvents[index];

          return _buildEventCard(event);
        },
      ),
    );
  }

  // Thẻ sự kiện
  Widget _buildEventCard(Event event) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: const CircleAvatar(child: Icon(Icons.event)),

        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Địa điểm: ${event.location}'),

              const SizedBox(height: 4),

              Text('Organizer: ${event.organizerName ?? 'Không xác định'}'),

              const SizedBox(height: 4),

              Text(
                'Trạng thái: ${_statusLabel(event.status)}',
                style: TextStyle(
                  color: _statusColor(event.status),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),

        onTap: () {
          _showEventDetail(event);
        },
      ),
    );
  }

  Future<void> _confirmAndCancelEvent(Event event) async {
    if (_isCancelling) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận hủy sự kiện'),
        content: Text(
          'Bạn có chắc chắn muốn hủy sự kiện "${event.title}"?\n\n'
          'Toàn bộ vé còn hiệu lực và đơn đặt vé liên quan sẽ tự động bị hủy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Quay lại'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hủy sự kiện'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      await ref.read(adminEventRepositoryProvider).cancelEvent(event.id);
      if (!mounted) return;

      ref.invalidate(adminEventsProvider);
      ref.invalidate(adminDashboardProvider);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Đã hủy sự kiện và đồng bộ hủy các vé liên quan.'),
            backgroundColor: Colors.green,
          ),
        );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Không thể hủy sự kiện: $error'),
            backgroundColor: Colors.red,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  // Xem chi tiết sự kiện
  void _showEventDetail(Event event) {
    showDialog<void>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Chi tiết sự kiện'),

          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailRow('ID', event.id.toString()),

                _detailRow('Tên', event.title),

                _detailRow(
                  'Organizer',
                  event.organizerName ?? 'Không xác định',
                ),

                _detailRow('Danh mục', event.categoryName ?? 'Không xác định'),

                _detailRow('Địa điểm', event.location),

                _detailRow('Trạng thái', _statusLabel(event.status)),

                _detailRow('Bắt đầu', _formatDate(event.startTime)),

                _detailRow('Kết thúc', _formatDate(event.endTime)),

                _detailRow('Mô tả', event.description ?? 'Không có mô tả'),
              ],
            ),
          ),

          actions: [
            if (event.status == 'PUBLISHED')
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: _isCancelling
                    ? null
                    : () {
                        Navigator.pop(dialogContext);
                        _confirmAndCancelEvent(event);
                      },
                child: const Text('Hủy sự kiện'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Text('$label: $value'),
    );
  }

  // Chuyển trạng thái sang tiếng Việt
  String _statusLabel(String status) {
    switch (status) {
      case 'DRAFT':
        return 'Bản nháp';

      case 'PUBLISHED':
        return 'Đã xuất bản';

      case 'CANCELLED':
        return 'Đã hủy';

      case 'COMPLETED':
        return 'Đã kết thúc';

      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'DRAFT':
        return Colors.orange;

      case 'PUBLISHED':
        return Colors.green;

      case 'CANCELLED':
        return Colors.red;

      case 'COMPLETED':
        return Colors.blue;

      default:
        return Colors.grey;
    }
  }

  // Định dạng ngày giờ
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }
}
