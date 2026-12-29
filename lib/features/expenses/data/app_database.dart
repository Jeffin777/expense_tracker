import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'expense_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ExpenseRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'expense_tracker'));

  @override
  int get schemaVersion => 1;
  Stream<List<ExpenseRow>> watchAllExpenses() {
    return (select(
      expenseRows,
    )..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  }

  Future<List<ExpenseRow>> expensesBetween(DateTime start, DateTime end) {
    return (select(expenseRows)
          ..where((t) => t.date.isBetweenValues(start, end))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Future<void> insertExpense(ExpenseRowsCompanion row) =>
      into(expenseRows).insert(row);

  Future<void> updateExpenseRow(String id, ExpenseRowsCompanion row) =>
      (update(expenseRows)..where((t) => t.id.equals(id))).write(row);

  Future<void> deleteExpenseById(String id) =>
      (delete(expenseRows)..where((t) => t.id.equals(id))).go();
}
