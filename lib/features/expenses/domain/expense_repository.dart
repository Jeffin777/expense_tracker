import 'expense.dart';

class ExpenseStorageException implements Exception {
  const ExpenseStorageException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class ExpenseRepository {
  Stream<List<Expense>> watchAll();
  Future<void> add(Expense expense);
  Future<void> update(Expense expense);
  Future<void> delete(String id);
}
