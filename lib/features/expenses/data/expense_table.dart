import 'package:drift/drift.dart';

@TableIndex(name: 'expense_date_idx', columns: {#date})
class ExpenseRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 60)();
  IntColumn get amountPaise => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get category => text()();

  @override
  Set<Column> get primaryKey => {id};
}
