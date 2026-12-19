import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/models/admin_dashboard.dart';

class AdminOverviewChartCard extends StatelessWidget {
  const AdminOverviewChartCard({super.key, required this.dashboard});

  final AdminDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final otherEvents = math.max(
      0,
      dashboard.totalEvents -
          dashboard.publishedEvents -
          dashboard.cancelledEvents,
    );

    final barValues = <double>[
      dashboard.totalParticipants.toDouble(),
      dashboard.totalOrganizers.toDouble(),
      dashboard.totalEvents.toDouble(),
      dashboard.soldTickets.toDouble(),
      dashboard.checkedInTickets.toDouble(),
    ];

    final maxVal = barValues.reduce(math.max);
    final maxY = maxVal <= 0 ? 5.0 : (maxVal * 1.25).ceilToDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Biểu đồ cột: Tổng quan chỉ số hệ thống
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Biểu đồ tổng quan hệ thống',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 210,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(
                        show: true,
                        drawVerticalLine: false,
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            getTitlesWidget: (value, meta) {
                              const labels = [
                                'User',
                                'Org',
                                'Sự kiện',
                                'Vé bán',
                                'Check-in',
                              ];
                              final idx = value.toInt();
                              if (idx < 0 || idx >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  labels[idx],
                                  style: const TextStyle(fontSize: 11),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        _barGroup(0, barValues[0], Colors.blue),
                        _barGroup(1, barValues[1], Colors.orange),
                        _barGroup(2, barValues[2], Colors.purple),
                        _barGroup(3, barValues[3], Colors.green),
                        _barGroup(4, barValues[4], Colors.deepPurple),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Biểu đồ tròn: Phân bố trạng thái sự kiện
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tỷ lệ trạng thái sự kiện',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (dashboard.totalEvents <= 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('Chưa có dữ liệu sự kiện để vẽ biểu đồ.'),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 38,
                        sectionsSpace: 2,
                        sections: [
                          if (dashboard.publishedEvents > 0)
                            _pieSection(
                              dashboard.publishedEvents.toDouble(),
                              Colors.green,
                            ),
                          if (dashboard.cancelledEvents > 0)
                            _pieSection(
                              dashboard.cancelledEvents.toDouble(),
                              Colors.red,
                            ),
                          if (otherEvents > 0)
                            _pieSection(
                              otherEvents.toDouble(),
                              Colors.blueGrey,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _legendItem(
                        Colors.green,
                        'Đã xuất bản (${dashboard.publishedEvents})',
                      ),
                      _legendItem(
                        Colors.red,
                        'Đã hủy (${dashboard.cancelledEvents})',
                      ),
                      _legendItem(
                        Colors.blueGrey,
                        'Nháp / Kết thúc ($otherEvents)',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _barGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  PieChartSectionData _pieSection(double value, Color color) {
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 46,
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
