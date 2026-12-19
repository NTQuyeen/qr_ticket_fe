import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../events/presentation/providers/event_providers.dart';
import '../../../organizer/data/models/organizer_event_statistics.dart';
import '../widgets/organizer_statistics_chart_card.dart';

class OrganizerEventStatisticsScreen extends ConsumerWidget {
  final int eventId;

  const OrganizerEventStatisticsScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statisticsAsync = ref.watch(
      organizerEventStatisticsProvider(eventId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Thống kê sự kiện')),
      body: statisticsAsync.when(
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
                  'Không thể tải dữ liệu thống kê.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(organizerEventStatisticsProvider(eventId));
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
        data: (statistics) => _buildStatistics(context, ref, statistics),
      ),
    );
  }

  Widget _buildStatistics(
    BuildContext context,
    WidgetRef ref,
    OrganizerEventStatistics statistics,
  ) {
    final theme = Theme.of(context);

    final checkInRate = statistics.soldTickets == 0
        ? 0.0
        : statistics.checkedInTickets / statistics.soldTickets;

    final salesRate = statistics.totalTickets == 0
        ? 0.0
        : statistics.soldTickets / statistics.totalTickets;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(organizerEventStatisticsProvider(eventId));
        await ref.read(organizerEventStatisticsProvider(eventId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(statistics.eventTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Tổng quan tình hình bán vé và check-in của sự kiện.'),
          const SizedBox(height: 24),

          _buildTicketOverview(context, statistics, salesRate),
          const SizedBox(height: 16),
          OrganizerStatisticsChartCard(statistics: statistics),

          const SizedBox(height: 24),

          Text('Tình trạng vé', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),

          _buildStatCard(
            context,
            title: 'Tổng số vé',
            value: statistics.totalTickets,
            icon: Icons.confirmation_number_outlined,
          ),

          _buildStatCard(
            context,
            title: 'Vé đã bán',
            value: statistics.soldTickets,
            icon: Icons.shopping_cart_outlined,
          ),

          _buildStatCard(
            context,
            title: 'Vé còn lại',
            value: statistics.remainingTickets,
            icon: Icons.inventory_2_outlined,
          ),

          _buildStatCard(
            context,
            title: 'Vé đã hủy',
            value: statistics.cancelledTickets,
            icon: Icons.cancel_outlined,
          ),

          const SizedBox(height: 24),

          Text('Tình trạng check-in', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),

          _buildStatCard(
            context,
            title: 'Đã check-in',
            value: statistics.checkedInTickets,
            icon: Icons.how_to_reg_outlined,
          ),

          _buildStatCard(
            context,
            title: 'Chưa check-in',
            value: statistics.notCheckedInTickets,
            icon: Icons.pending_actions_outlined,
          ),

          const SizedBox(height: 24),

          _buildCheckInOverview(context, statistics, checkInRate),
        ],
      ),
    );
  }

  Widget _buildTicketOverview(
    BuildContext context,
    OrganizerEventStatistics statistics,
    double salesRate,
  ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tỷ lệ bán vé', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),

            Text(
              '${statistics.soldTickets} / ${statistics.totalTickets} vé',
              style: theme.textTheme.headlineMedium,
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: salesRate.clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
            ),

            const SizedBox(height: 8),

            Text('${(salesRate * 100).toStringAsFixed(1)}% sức chứa'),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInOverview(
    BuildContext context,
    OrganizerEventStatistics statistics,
    double checkInRate,
  ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tỷ lệ check-in', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),

            Text(
              '${statistics.checkedInTickets} / ${statistics.soldTickets} vé',
              style: theme.textTheme.headlineMedium,
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: checkInRate.clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
            ),

            const SizedBox(height: 8),

            Text('${(checkInRate * 100).toStringAsFixed(1)}% số vé đã bán'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required int value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        trailing: Text(value.toString(), style: theme.textTheme.titleLarge),
      ),
    );
  }
}
