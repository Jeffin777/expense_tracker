import 'package:expense_tracker/features/expenses/domain/category.dart';
import 'package:expense_tracker/features/expenses/domain/expense.dart';
import 'package:expense_tracker/features/stats/aggregation.dart';
import 'package:flutter_test/flutter_test.dart';

Expense _e(String id, int paise, DateTime date, Category c) =>
    Expense(id: id, title: id, amountPaise: paise, date: date, category: c);

void main() {
  final dec = DateTime(2026, 12);

  group('totalsByCategory', () {
    test('sums per category and ignores other months', () {
      final expenses = [
        _e('a', 1000, DateTime(2026, 12, 5), Category.food),
        _e('b', 2500, DateTime(2026, 12, 20), Category.food),
        _e('c', 4000, DateTime(2026, 12, 9), Category.bills),
        _e('d', 9999, DateTime(2026, 11, 30), Category.food),
      ];
      final totals = totalsByCategory(expenses, dec);
      expect(totals[Category.food], 3500);
      expect(totals[Category.bills], 4000);
      expect(totals.length, 2);
    });

    test('month boundaries are respected', () {
      final expenses = [
        _e('last', 100, DateTime(2026, 12, 31, 23, 59), Category.other),
        _e('next', 200, DateTime(2027, 1, 1), Category.other),
      ];
      expect(totalsByCategory(expenses, dec)[Category.other], 100);
    });

    test('empty month gives an empty map', () {
      expect(totalsByCategory([], dec), isEmpty);
    });
  });

  group('totalsByDay', () {
    test('has one entry per day, zeros included', () {
      final totals = totalsByDay([
        _e('a', 500, DateTime(2026, 12, 3), Category.food),
      ], dec);
      expect(totals.length, 31);
      expect(totals[2], 500);
      expect(totals.where((t) => t == 0).length, 30);
    });

    test('February has 28 days in 2026', () {
      expect(totalsByDay([], DateTime(2026, 2)).length, 28);
    });
  });
}
