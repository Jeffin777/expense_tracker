import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../expenses/domain/category.dart';

class CategoryPieChart extends StatefulWidget {
  const CategoryPieChart({super.key, required this.totals});

  final Map<Category, int> totals;

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final entries = widget.totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AspectRatio(
      aspectRatio: 1.4,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              final index = response?.touchedSection?.touchedSectionIndex;
              setState(() {
                _touched = (!event.isInterestedForInteractions || index == null)
                    ? -1
                    : index;
              });
            },
          ),
          sections: [
            for (var i = 0; i < entries.length; i++)
              PieChartSectionData(
                value: entries[i].value.toDouble(),
                color: entries[i].key.color,
                radius: i == _touched ? 70 : 60,
                title: i == _touched ? formatMoney(entries[i].value) : '',
                titleStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DailyBarChart extends StatelessWidget {
  const DailyBarChart({super.key, required this.totals});

  /// One total (in paise) per day of the month, zeros included.
  final List<int> totals;

  @override
  Widget build(BuildContext context) {
    final maxPaise = totals.fold<int>(0, max);
    final maxY = maxPaise == 0 ? 1.0 : maxPaise / 100 * 1.2;
    final color = Theme.of(context).colorScheme.primary;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return AspectRatio(
      aspectRatio: 1.4,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                    'Day ${group.x}\n${formatMoney(totals[group.x - 1])}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: maxY / 4,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    NumberFormat.compact().format(value),
                    style: labelStyle,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final day = value.toInt();
                  if (day != 1 && day % 5 != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text('$day', style: labelStyle),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < totals.length; i++)
              BarChartGroupData(
                x: i + 1,
                barRods: [
                  BarChartRodData(
                    toY: totals[i] / 100,
                    width: 6,
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
