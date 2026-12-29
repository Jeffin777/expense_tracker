import '../expenses/domain/category.dart';
import '../expenses/domain/expense.dart';

bool _inMonth(Expense e, DateTime month) =>
    e.date.year == month.year && e.date.month == month.month;

/// Total paise per category for the given month. Empty categories are left out.
Map<Category, int> totalsByCategory(List<Expense> expenses, DateTime month) {
  final totals = <Category, int>{};
  for (final e in expenses.where((e) => _inMonth(e, month))) {
    totals[e.category] = (totals[e.category] ?? 0) + e.amountPaise;
  }
  return totals;
}

/// One total per day of the month (index 0 = day 1), zeros included.
List<int> totalsByDay(List<Expense> expenses, DateTime month) {
  final days = DateTime(month.year, month.month + 1, 0).day;
  final totals = List<int>.filled(days, 0);
  for (final e in expenses.where((e) => _inMonth(e, month))) {
    totals[e.date.day - 1] += e.amountPaise;
  }
  return totals;
}
