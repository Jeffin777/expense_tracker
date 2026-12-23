import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters.dart';
import '../domain/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onTap});

  final Expense expense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: expense.category.color,
        child: Icon(expense.category.icon, color: Colors.white),
      ),
      title: Text(expense.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(DateFormat('d MMM').format(expense.date)),
      trailing: Text(formatMoney(expense.amountPaise)),
    );
  }
}
