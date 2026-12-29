import 'package:drift/drift.dart';

import '../domain/category.dart';
import '../domain/expense.dart';
import '../domain/expense_repository.dart';
import 'app_database.dart';

class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._db);

  final AppDatabase _db;

  Expense _toExpense(ExpenseRow row) => Expense(
    id: row.id,
    title: row.title,
    amountPaise: row.amountPaise,
    date: row.date,
    category: Category.values.firstWhere(
      (c) => c.name == row.category,
      orElse: () => Category.other,
    ),
  );

  @override
  Stream<List<Expense>> watchAll() =>
      _db.watchAllExpenses().map((rows) => rows.map(_toExpense).toList());

  @override
  Future<void> add(Expense e) async {
    try {
      await _db.insertExpense(
        ExpenseRowsCompanion.insert(
          id: e.id,
          title: e.title,
          amountPaise: e.amountPaise,
          date: e.date,
          category: e.category.name,
        ),
      );
    } catch (_) {
      throw const ExpenseStorageException('Could not save the expense');
    }
  }

  @override
  Future<void> update(Expense e) async {
    try {
      await _db.updateExpenseRow(
        e.id,
        ExpenseRowsCompanion(
          title: Value(e.title),
          amountPaise: Value(e.amountPaise),
          date: Value(e.date),
          category: Value(e.category.name),
        ),
      );
    } catch (_) {
      throw const ExpenseStorageException('Could not update the expense');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _db.deleteExpenseById(id);
    } catch (_) {
      throw const ExpenseStorageException('Could not delete the expense');
    }
  }
}
