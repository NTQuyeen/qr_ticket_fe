import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';

import '../../data/models/event.dart';
import '../providers/event_providers.dart';

class OrganizerEventActions extends ConsumerWidget {
  final Event event;

  const OrganizerEventActions({super.key, required this.event});

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();

      ref.invalidate(myOrganizerEventsProvider);
      ref.invalidate(eventsProvider);
      ref.invalidate(eventDetailProvider(event.id));
      ref.invalidate(organizerEventDetailProvider(event.id));

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!context.mounted) return;

      // Trích xuất thông điệp ngắn gọn từ response của server
      String message = error.toString();
      if (error is DioException && error.response?.data is Map) {
        final data = error.response!.data as Map;
        message =
            data['message']?.toString() ?? data['error']?.toString() ?? message;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Thao tác thất bại: $message')));
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Không'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Xác Nhận'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(eventRepositoryProvider);

    if (event.status == 'DRAFT') {
      return Wrap(
        spacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: () {
              context.push('/organizer/events/${event.id}/edit');
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Sửa'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await _confirm(
                context,
                title: 'Xuất bản sự kiện',
                message:
                    'Bạn có chắc muốn xuất bản sự kiện này? '
                    'Sự kiện phải có ít nhất một loại vé.',
              );
              if (!confirmed || !context.mounted) return;

              await _runAction(
                context,
                ref,
                () async => await repository.publishEvent(event.id),
                'Xuất bản sự kiện thành công',
              );
            },
            icon: const Icon(Icons.publish),
            label: const Text('Xuất bản'),
          ),
          IconButton(
            tooltip: 'Xóa sự kiện',
            color: Theme.of(context).colorScheme.error,
            onPressed: () async {
              final confirmed = await _confirm(
                context,
                title: 'Xóa sự kiện',
                message:
                    'Bạn có chắc muốn xóa sự kiện "${event.title}"? '
                    'Thao tác này không thể hoàn tác.',
              );
              if (!confirmed || !context.mounted) return;
              await _runAction(
                context,
                ref,
                () => repository.deleteEvent(event.id),
                'Đã xóa sự kiện.',
              );
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      );
    }
    if (event.status == 'PUBLISHED') {
      return OutlinedButton.icon(
        onPressed: () async {
          final confirmed = await _confirm(
            context,
            title: 'Hủy sự kiện',
            message: 'Bạn có chắc muốn hủy sự kiện "${event.title}"?',
          );
          if (!confirmed || !context.mounted) return;

          await _runAction(
            context,
            ref,
            () async => await repository.cancelEvent(event.id),
            'Đã hủy sự kiện',
          );
        },
        icon: const Icon(Icons.cancel_outlined),
        label: const Text('Hủy sự kiện'),
      );
    }
    return const SizedBox.shrink();
  }
}
