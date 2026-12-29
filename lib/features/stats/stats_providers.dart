import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../expenses/domain/category.dart';
import '../expenses/presentation/expense_providers.dart';
import 'aggregation.dart';

class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, DateTime>(
        SelectedMonthNotifier.new);

final categoryTotalsProvider = Provider<Map<Category, int>>((ref) {
  final expenses = ref.watch(expensesProvider).value ?? const [];
  return totalsByCategory(expenses, ref.watch(selectedMonthProvider));
});

final dailyTotalsProvider = Provider<List<int>>((ref) {
  final expenses = ref.watch(expensesProvider).value ?? const [];
  return totalsByDay(expenses, ref.watch(selectedMonthProvider));
});
