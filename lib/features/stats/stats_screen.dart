import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../expenses/presentation/expense_providers.dart';
import 'chart_widgets.dart';
import 'stats_providers.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesProvider);
    final daily = ref.watch(dailyTotalsProvider);
    final month = ref.watch(selectedMonthProvider);
    final totals = ref.watch(categoryTotalsProvider);
    final grandTotal = totals.values.fold(0, (a, b) => a + b);
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous month',
                icon: const Icon(Icons.chevron_left),
                onPressed: () =>
                    ref.read(selectedMonthProvider.notifier).previous(),
              ),
              Text(
                DateFormat.yMMMM().format(month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Next month',
                icon: const Icon(Icons.chevron_right),
                onPressed: () =>
                    ref.read(selectedMonthProvider.notifier).next(),
              ),
            ],
          ),
          Expanded(
            child: expensesAsync.isLoading
                ? const Center(child: CircularProgressIndicator())
                : grandTotal == 0
                ? const Center(child: Text('No spending this month'))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      CategoryPieChart(totals: totals),
                      const SizedBox(height: 24),
                      Text(
                        'Daily spending',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DailyBarChart(totals: daily),
                      const SizedBox(height: 16),
                      for (final entry in sorted)
                        ListTile(
                          leading: CircleAvatar(
                            radius: 8,
                            backgroundColor: entry.key.color,
                          ),
                          title: Text(entry.key.label),
                          subtitle: Text(
                            '${(entry.value * 100 / grandTotal).round()}%',
                          ),
                          trailing: Text(formatMoney(entry.value)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
