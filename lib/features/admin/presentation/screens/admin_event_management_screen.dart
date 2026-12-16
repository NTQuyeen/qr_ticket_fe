import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../events/data/models/event.dart';
import '../providers/admin_event_providers.dart';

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
