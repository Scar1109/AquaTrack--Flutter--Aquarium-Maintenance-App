import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../domain/water_test_log_model.dart';
import 'package:intl/intl.dart';

class WaterParameterChart extends StatelessWidget {
  final List<WaterTestLogModel> logs;
  final String parameter;
  final double Function(WaterTestLogModel) getValue;
  final Color lineColor;

  const WaterParameterChart({
    super.key,
    required this.logs,
    required this.parameter,
    required this.getValue,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return const Center(child: Text('No data for chart'));
    }

    // Sort chronologically for charting
    final sortedLogs = List<WaterTestLogModel>.from(logs)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final spots = sortedLogs.asMap().entries.map((e) {
      final value = getValue(e.value);
      return FlSpot(e.key.toDouble(), value);
    }).toList();

    return IosRoundedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$parameter Trend',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < 0 || value.toInt() >= sortedLogs.length) {
                          return const SizedBox.shrink();
                        }
                        // Only show first and last to prevent crowding on small screen
                        if (value.toInt() == 0 || value.toInt() == sortedLogs.length - 1) {
                          final date = sortedLogs[value.toInt()].timestamp;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              DateFormat('MMM d').format(date),
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: lineColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: lineColor,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: lineColor.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
