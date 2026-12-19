import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../providers/admin_dashboard_providers.dart';
import '../../data/models/admin_dashboard.dart';
import '../widgets/admin_overview_chart_card.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Hồ sơ cá nhân',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text(
                    'Không thể tải dữ liệu Dashboard.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(adminDashboardProvider);
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        },
        data: (dashboard) {
          return _buildDashboard(context, ref, dashboard);
        },
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    AdminDashboard dashboard,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(adminDashboardProvider);
        await ref.read(adminDashboardProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tổng quan hệ thống',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),
          AdminOverviewChartCard(dashboard: dashboard),

          const SizedBox(height: 16),
          // Thống kê người dùng
          _sectionTitle('Quản lý người dùng'),

          _statCard(
            title: 'Người tham gia',
            value: dashboard.totalParticipants,
            subtitle: '${dashboard.activeParticipants} đang hoạt động',
            icon: Icons.people,
            color: Colors.blue,
          ),

          _statCard(
            title: 'Organizer',
            value: dashboard.totalOrganizers,
            subtitle: '${dashboard.activeOrganizers} đang hoạt động',
            icon: Icons.manage_accounts,
            color: Colors.orange,
          ),

          const SizedBox(height: 16),

          // Thống kê sự kiện
          _sectionTitle('Quản lý sự kiện'),

          _statCard(
            title: 'Tổng số sự kiện',
            value: dashboard.totalEvents,
            subtitle: '${dashboard.publishedEvents} đã xuất bản',
            icon: Icons.event,
            color: Colors.purple,
          ),

          _statCard(
            title: 'Sự kiện đã hủy',
            value: dashboard.cancelledEvents,
            subtitle: 'Sự kiện có trạng thái CANCELLED',
            icon: Icons.event_busy,
            color: Colors.red,
          ),

          _statCard(
            title: 'Danh mục sự kiện',
            value: dashboard.totalCategories,
            subtitle: 'Tổng số danh mục',
            icon: Icons.category,
            color: Colors.teal,
          ),

          const SizedBox(height: 16),

          // Thống kê vé và booking
          _sectionTitle('Booking và vé'),

          _statCard(
            title: 'Booking đã xác nhận',
            value: dashboard.confirmedBookings,
            subtitle: 'Trạng thái CONFIRMED',
            icon: Icons.receipt_long,
            color: Colors.indigo,
          ),

          _statCard(
            title: 'Vé đã bán',
            value: dashboard.soldTickets,
            subtitle: 'Bao gồm vé VALID và USED',
            icon: Icons.confirmation_number,
            color: Colors.green,
          ),

          _statCard(
            title: 'Vé đã check-in',
            value: dashboard.checkedInTickets,
            subtitle: 'Số bản ghi check-in',
            icon: Icons.qr_code_scanner,
            color: Colors.deepPurple,
          ),

          _statCard(
            title: 'Tổng giá trị booking xác nhận',
            value: _formatMoney(dashboard.confirmedBookingValue),
            subtitle: 'Không phải doanh thu đã thu thực tế',
            icon: Icons.payments,
            color: Colors.brown,
            isMoney: true,
          ),

          const SizedBox(height: 24),

          // Điều hướng đến các chức năng quản trị
          _sectionTitle('Chức năng quản trị'),

          _navigationButton(
            context,
            title: 'Quản lý danh mục',
            icon: Icons.category,
            route: '/admin/categories',
          ),

          _navigationButton(
            context,
            title: 'Quản lý Organizer',
            icon: Icons.manage_accounts,
            route: '/admin/organizers',
          ),

          _navigationButton(
            context,
            title: 'Quản lý người tham gia',
            icon: Icons.people,
            route: '/admin/participants',
          ),
          _navigationButton(
            context,
            title: 'Quản lý sự kiện',
            icon: Icons.event,
            route: '/admin/events',
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required dynamic value,
    required String subtitle,
    required IconData icon,
    required Color color,
    bool isMoney = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: Text(
          isMoney ? '$value đ' : value.toString(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _navigationButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String route,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => context.push(route),
      ),
    );
  }

  String _formatMoney(double amount) {
    final value = amount.toStringAsFixed(0);
    final result = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return result.toString();
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await ref.read(authProvider.notifier).logout();
  }
}
