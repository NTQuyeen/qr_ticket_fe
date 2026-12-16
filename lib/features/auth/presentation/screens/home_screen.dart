import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;

    final role = user?.role.toUpperCase() ?? 'USER';

    String roleLabel;

    switch (role) {
      case 'ADMIN':
        roleLabel = 'Quản trị viên';
        break;
      case 'ORGANIZER':
        roleLabel = 'Ban tổ chức';
        break;
      default:
        roleLabel = 'Người tham gia';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Ticket'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              Text(
                'Xin chào, ${user?.name ?? 'bạn'}!',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Vai trò: $roleLabel'),
              const SizedBox(height: 24),
              const Text(
                'Bạn đã đăng nhập thành công. '
                'Các chức năng sự kiện và vé sẽ được tích hợp ở giai đoạn tiếp theo.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
