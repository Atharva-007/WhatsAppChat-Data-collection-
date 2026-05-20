import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class NdviChart extends StatelessWidget {
  const NdviChart({required this.samples, super.key});

  final List<double> samples;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 1,
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: colors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: colors.primary.withAlpha(35),
            ),
            spots: [
              for (var i = 0; i < samples.length; i++)
                FlSpot(i.toDouble(), samples[i]),
            ],
          ),
        ],
      ),
    );
  }
}
