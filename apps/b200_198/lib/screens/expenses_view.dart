import 'package:flutter/material.dart';

import '../data/expense_store.dart';
import '../models/expense.dart';
import '../widgets/common.dart';
import '../widgets/expense_tile.dart';

class ExpensesView extends StatelessWidget {
  const ExpensesView({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    if (store.isEmpty) {
      return const EmptyState(
        icon: Icons.savings_outlined,
        title: 'No expenses yet',
        message: 'Tap "Add expense" to record your first purchase.',
      );
    }

    final ThemeData theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: <Widget>[
        TotalCard(store: store),
        const SizedBox(height: 20),
        Text('Recent expenses', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final Expense expense in store.expenses)
          ExpenseTile(
            expense: expense,
            onDelete: () => _delete(context, expense),
          ),
      ],
    );
  }

  void _delete(BuildContext context, Expense expense) {
    store.removeById(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.add(expense),
          ),
        ),
      );
  }
}
