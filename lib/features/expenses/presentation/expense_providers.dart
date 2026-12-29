import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/drift_expense_repository.dart';
import '../domain/expense.dart';
import '../domain/expense_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => DriftExpenseRepository(ref.watch(databaseProvider)),
);

class ExpensesNotifier extends StreamNotifier<List<Expense>> {
  @override
  Stream<List<Expense>> build() =>
      ref.watch(expenseRepositoryProvider).watchAll();

  Future<void> add(Expense expense) =>
      ref.read(expenseRepositoryProvider).add(expense);

  Future<void> updateExpense(Expense expense) =>
      ref.read(expenseRepositoryProvider).update(expense);

  Future<void> delete(String id) =>
      ref.read(expenseRepositoryProvider).delete(id);
}

final expensesProvider =
    StreamNotifierProvider<ExpensesNotifier, List<Expense>>(
      ExpensesNotifier.new,
    );

/// Newest first.
final sortedExpensesProvider = Provider<List<Expense>>((ref) {
  final all = ref.watch(expensesProvider).value ?? const <Expense>[];
  return [...all]..sort((a, b) => b.date.compareTo(a.date));
});

final thisMonthExpensesProvider = Provider<List<Expense>>((ref) {
  final now = DateTime.now();
  final all = ref.watch(expensesProvider).value ?? const <Expense>[];
  return all
      .where((e) => e.date.year == now.year && e.date.month == now.month)
      .toList();
});
final thisMonthTotalProvider = Provider<int>((ref) {
  return ref
      .watch(thisMonthExpensesProvider)
      .fold(0, (sum, e) => sum + e.amountPaise);
});
