import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/models/organizer_event_statistics.dart';

class OrganizerStatisticsChartCard extends StatelessWidget {
  const OrganizerStatisticsChartCard({super.key, required this.statistics});

  final OrganizerEventStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final totalPoints =
        statistics.checkedInTickets +
        statistics.notCheckedInTickets +
        statistics.remainingTickets +
        statistics.cancelledTickets;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Biểu đồ phân bố vé',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (totalPoints <= 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text('Chưa có dữ liệu vé để hiển thị biểu đồ.'),
                ),
              )
            else ...[
              SizedBox(
                height: 190,
                child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                    sections: [
                      if (statistics.checkedInTickets > 0)
                        _pieSection(
                          statistics.checkedInTickets.toDouble(),
                          Colors.green,
                        ),
                      if (statistics.notCheckedInTickets > 0)
                        _pieSection(
                          statistics.notCheckedInTickets.toDouble(),
                          Colors.blue,
                        ),
                      if (statistics.remainingTickets > 0)
                        _pieSection(
                          statistics.remainingTickets.toDouble(),
                          Colors.grey,
                        ),
                      if (statistics.cancelledTickets > 0)
                        _pieSection(
                          statistics.cancelledTickets.toDouble(),
                          Colors.red,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _legendItem(
                    Colors.green,
                    'Đã check-in (${statistics.checkedInTickets})',
                  ),
                  _legendItem(
                    Colors.blue,
                    'Chưa check-in (${statistics.notCheckedInTickets})',
                  ),
                  _legendItem(
                    Colors.grey,
                    'Còn lại (${statistics.remainingTickets})',
                  ),
                  _legendItem(
                    Colors.red,
                    'Đã hủy (${statistics.cancelledTickets})',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  PieChartSectionData _pieSection(double value, Color color) {
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 48,
      title: value.toInt().toString(),
      titleStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
