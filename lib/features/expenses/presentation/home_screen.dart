import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/expense.dart';
import '../../stats/stats_screen.dart';
import 'empty_state.dart';
import 'expense_form_page.dart';
import 'expense_providers.dart';
import 'expense_tile.dart';
import 'summary_card.dart';
import 'filter_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _addExpense(BuildContext context, WidgetRef ref) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const ExpenseFormPage()),
    );
    if (result == null || !context.mounted) return;
    ref.read(expensesProvider.notifier).add(result);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense saved')));
  }

  Future<void> _editExpense(
    BuildContext context,
    WidgetRef ref,
    Expense expense,
  ) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => ExpenseFormPage(expense: expense)),
    );
    if (result == null || !context.mounted) return;
    ref.read(expensesProvider.notifier).updateExpense(result);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense updated')));
  }

  void _deleteExpense(BuildContext context, WidgetRef ref, Expense expense) {
    ref.read(expensesProvider.notifier).delete(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Expense deleted'),
          persist: false,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => ref.read(expensesProvider.notifier).add(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesProvider);
    final visible = ref.watch(filteredExpensesProvider);
    final count = ref.watch(thisMonthExpensesProvider.select((l) => l.length));
    final total = ref.watch(thisMonthTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            tooltip: 'Statistics',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SummaryCard(month: DateTime.now(), totalPaise: total, count: count),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search',
              ),
              onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
            ),
          ),
          Expanded(
            child: expensesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Something went wrong'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => ref.invalidate(expensesProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (all) => all.isEmpty
                  ? const EmptyState()
                  : visible.isEmpty
                  ? const Center(child: Text('No matching expenses'))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final expense = visible[index];
                        return Dismissible(
                          key: ValueKey(expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 16),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) =>
                              _deleteExpense(context, ref, expense),
                          child: ExpenseTile(
                            expense: expense,
                            onTap: () => _editExpense(context, ref, expense),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExpense(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
