import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../events/presentation/providers/event_providers.dart';
import '../../data/models/organizer_event_attendee.dart';

class OrganizerEventAttendeesScreen extends ConsumerStatefulWidget {
  final int eventId;

  const OrganizerEventAttendeesScreen({super.key, required this.eventId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() {
    return _OrganizerEventAttendeesScreenState();
  }
}

class _OrganizerEventAttendeesScreenState
    extends ConsumerState<OrganizerEventAttendeesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OrganizerEventAttendee> _filterAttendees(
    List<OrganizerEventAttendee> attendees,
  ) {
    if (_searchQuery.trim().isEmpty) {
      return attendees;
    }

    final query = _searchQuery.toLowerCase().trim();

    return attendees.where((attendee) {
      return attendee.name.toLowerCase().contains(query) ||
          attendee.email.toLowerCase().contains(query) ||
          attendee.bookingCode.toLowerCase().contains(query) ||
          attendee.ticketTypeName.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final attendeesAsync = ref.watch(
      organizerEventAttendeesProvider(widget.eventId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Người tham dự'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () {
              ref.invalidate(organizerEventAttendeesProvider(widget.eventId));
            },
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: attendeesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Không thể tải danh sách người tham dự.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(
                      organizerEventAttendeesProvider(widget.eventId),
                    );
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
        data: (attendees) => _buildContent(attendees),
      ),
    );
  }

  Widget _buildContent(List<OrganizerEventAttendee> attendees) {
    final filteredAttendees = _filterAttendees(attendees);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(organizerEventAttendeesProvider(widget.eventId));

        await ref.read(organizerEventAttendeesProvider(widget.eventId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Tìm người tham dự',
              hintText: 'Tên, email, mã đơn, loại vé',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.people_alt_outlined, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nhóm đặt vé'),
                        Text(
                          '${attendees.length}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (attendees.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(Icons.people_outline, size: 56),
                  SizedBox(height: 12),
                  Text('Sự kiện chưa có người đặt vé.'),
                ],
              ),
            )
          else if (filteredAttendees.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 56),
                  SizedBox(height: 12),
                  Text('Không tìm thấy người tham dự.'),
                ],
              ),
            )
          else
            ...filteredAttendees.map(
              (attendee) => _buildAttendeeCard(attendee),
            ),
        ],
      ),
    );
  }

  Widget _buildAttendeeCard(OrganizerEventAttendee attendee) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(child: Icon(Icons.person_outline)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attendee.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(attendee.email),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            _buildInfoRow('Mã đơn', attendee.bookingCode),

            _buildInfoRow('Loại vé', attendee.ticketTypeName),

            _buildInfoRow('Tổng số vé', attendee.quantity.toString()),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildStatusChip(
                  'Đã check-in',
                  attendee.checkedInTickets,
                  Colors.green,
                ),
                _buildStatusChip(
                  'Chưa check-in',
                  attendee.notCheckedInTickets,
                  Colors.orange,
                ),
                _buildStatusChip(
                  'Đã hủy',
                  attendee.cancelledTickets,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, int value, Color color) {
    return Chip(
      avatar: Icon(Icons.circle, size: 10, color: color),
      label: Text('$label: $value'),
    );
  }
}
