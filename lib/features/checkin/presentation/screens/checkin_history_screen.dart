import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/checkin_providers.dart';

class CheckInHistoryScreen extends ConsumerWidget {
  final int eventId;

  const CheckInHistoryScreen({super.key, required this.eventId});

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(checkInHistoryProvider(eventId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử Check-in'),
        actions: [
          IconButton(
            tooltip: 'Tải Lại',
            onPressed: () {
              ref.invalidate(checkInHistoryProvider(eventId));
            },
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text('Không thể tải lịch sử Check-in.'),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                TextButton(
                  onPressed: () {
                    ref.invalidate(checkInHistoryProvider(eventId));
                  },
                  child: const Text('Thử Lại'),
                ),
              ],
            ),
          ),
        ),
        data: (records) {
          if (records.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 56),
                  SizedBox(height: 12),
                  Text('Sự kiện chưa có lượt Check-in nào.'),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(checkInHistoryProvider(eventId));
              await ref.read(checkInHistoryProvider(eventId).future);
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.check)),
                    title: Text(record.participantName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mã vé: ${record.ticketCode}'),
                        Text('Loại vé: ${record.ticketTypeName}'),
                        Text('Booking: ${record.bookingCode}'),
                        Text('Email: ${record.participantEmail}'),
                        Text('Thời gian: ${_formatDate(record.checkedInAt)}'),
                        Text('Check-in bởi: ${record.checkedInByName}'),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
