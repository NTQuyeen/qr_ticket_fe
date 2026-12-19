import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/events/presentation/providers/event_providers.dart';
import '../../../../features/events/data/models/event.dart';

import '../../../events/presentation/widgets/organizer_event_actions.dart';

class OrganizerDashboardScreen extends ConsumerWidget {
  const OrganizerDashboardScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản Ban tổ chức không?',
        ),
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
    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    final eventsAsync = ref.watch(myOrganizerEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sự kiện'),
        actions: [
          IconButton(
            tooltip: 'Tạo Sự Kiện',
            onPressed: () async {
              final result = await context.push('/organizer/events/new');
              if (result == true) {
                ref.invalidate(myOrganizerEventsProvider);
              }
            },
            icon: const Icon(Icons.add),
          ),
          SizedBox(width: 4),
          IconButton(
            tooltip: 'Hồ sơ cá nhân',
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
          SizedBox(width: 4),
          IconButton(
            tooltip: 'Đăng Xuất',
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myOrganizerEventsProvider);
          await ref.read(myOrganizerEventsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Xin chào, ${user?.name ?? 'Organizer'}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text('Quản lý sự kiện và hoạt động check-in của bạn.'),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.qr_code_scanner)),
                title: const Text('Quét QR Check-in'),
                subtitle: const Text('Xác thực vé tại cổng sự kiện'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/check-in'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sự kiện của tôi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            eventsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => Column(
                children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 8),
                  const Text('Không thể tải sự kiện.'),
                  Text(error.toString(), textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(myOrganizerEventsProvider);
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
              data: (events) {
                if (events.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.event_busy, size: 48),
                        SizedBox(height: 8),
                        Text('Bạn chưa tạo sự kiện nào.'),
                      ],
                    ),
                  );
                }
                return Column(
                  children: events
                      .map((event) => _OrganizerEventCard(event: event))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OrganizerEventCard extends StatelessWidget {
  final Event event;

  const _OrganizerEventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text('Địa điểm: ${event.location}'),
            Text('Trạng thái: ${event.status}'),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    context.push('/events/${event.id}');
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('Chi tiết'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    context.push('/organizer/events/${event.id}/check-ins');
                  },
                  icon: const Icon(Icons.history),
                  label: const Text('Lịch sử Check-in'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    context.push('/organizer/events/${event.id}/statistics');
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Thống kê'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    context.push('/organizer/events/${event.id}/attendees');
                  },
                  icon: const Icon(Icons.people_outline),
                  label: const Text('Người tham dự'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OrganizerEventActions(event: event),
          ],
        ),
      ),
    );
  }
}
