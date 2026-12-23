import 'category.dart';

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.date,
    required this.category,
  });

  final String id;
  final String title;
  final int amountPaise;
  final DateTime date;
  final Category category;

  Expense copyWith({
    String? title,
    int? amountPaise,
    DateTime? date,
    Category? category,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amountPaise: amountPaise ?? this.amountPaise,
      date: date ?? this.date,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Expense &&
      other.id == id &&
      other.title == title &&
      other.amountPaise == amountPaise &&
      other.date == date &&
      other.category == category;

  @override
  int get hashCode => Object.hash(id, title, amountPaise, date, category);
}
