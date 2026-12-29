import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/category.dart';
import '../domain/expense.dart';
import 'expense_providers.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

class CategoryFilterNotifier extends Notifier<Category?> {
  @override
  Category? build() => null;

  void set(Category? value) => state = value;
}

class DateRangeNotifier extends Notifier<DateTimeRange?> {
  @override
  DateTimeRange? build() => null;

  void set(DateTimeRange? value) => state = value;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final categoryFilterProvider =
    NotifierProvider<CategoryFilterNotifier, Category?>(
      CategoryFilterNotifier.new,
    );

final dateRangeProvider = NotifierProvider<DateRangeNotifier, DateTimeRange?>(
  DateRangeNotifier.new,
);

final filteredExpensesProvider = Provider<List<Expense>>((ref) {
  final expenses = ref.watch(sortedExpensesProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(categoryFilterProvider);
  final range = ref.watch(dateRangeProvider);

  return expenses.where((e) {
    if (query.isNotEmpty && !e.title.toLowerCase().contains(query)) {
      return false;
    }
    if (category != null && e.category != category) return false;
    if (range != null) {
      final end = range.end.add(const Duration(days: 1));
      if (e.date.isBefore(range.start) || !e.date.isBefore(end)) return false;
    }
    return true;
  }).toList();
});
