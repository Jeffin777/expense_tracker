import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';
import 'summary_card.dart';

import '../domain/category.dart';
import '../domain/expense.dart';
import 'expense_tile.dart';
import 'expense_form_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> _expenses = [
    Expense(
      id: '1',
      title: 'Pizza',
      amountPaise: 25000,
      date: DateTime(2026, 12, 16),
      category: Category.food,
    ),
    Expense(
      id: '2',
      title: 'Bus pass',
      amountPaise: 80000,
      date: DateTime(2026, 12, 15),
      category: Category.travel,
    ),
    Expense(
      id: '3',
      title: 'Electricity',
      amountPaise: 190000,
      date: DateTime(2026, 12, 12),
      category: Category.bills,
    ),
    Expense(
      id: '4',
      title: 'Shoes',
      amountPaise: 220000,
      date: DateTime(2026, 11, 28),
      category: Category.shopping,
    ),
    Expense(
      id: '5',
      title: 'Medicine',
      amountPaise: 34050,
      date: DateTime(2026, 11, 20),
      category: Category.health,
    ),
    Expense(
      id: '6',
      title: 'A very very long title that should never break the layout',
      amountPaise: 999999900,
      date: DateTime(2026, 12, 17),
      category: Category.other,
    ),
  ];
  Future<void> _editExpense(Expense expense) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => ExpenseFormPage(expense: expense)),
    );
    if (result == null || !mounted) return;
    setState(() {
      final i = _expenses.indexWhere((e) => e.id == result.id);
      if (i != -1) _expenses[i] = result;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense updated')));
  }

  Future<void> _addExpense() async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const ExpenseFormPage()),
    );
    if (result == null || !mounted) return;
    setState(() => _expenses.add(result));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense saved')));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    final thisMonth = _expenses.where(
      (e) => e.date.year == now.year && e.date.month == now.month,
    );
    final total = thisMonth.fold(0, (sum, e) => sum + e.amountPaise);

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SummaryCard(month: now, totalPaise: total, count: thisMonth.length),
          Expanded(
            child: sorted.isEmpty
                ? const EmptyState()
                : ListView.builder(
                    itemCount: sorted.length,
                    itemBuilder: (context, index) => ExpenseTile(
                      key: ValueKey(sorted[index].id),
                      expense: sorted[index],
                      onTap: () => _editExpense(sorted[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
