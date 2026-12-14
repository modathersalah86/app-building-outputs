import 'package:flutter/material.dart';

import '../data/expense_store.dart';
import '../models/expense.dart';
import '../widgets/add_expense_sheet.dart';
import 'expenses_view.dart';
import 'summary_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseStore _store = ExpenseStore();
  int _index = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _addExpense() async {
    final Expense? expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const AddExpenseSheet(),
    );
    if (expense == null) {
      return;
    }
    _store.add(expense);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Added "${expense.title}"')));
  }

  Future<void> _confirmClear() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all expenses?'),
        content: const Text('This removes every saved expense.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _store.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final bool hasExpenses = _store.expenses.isNotEmpty;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Tracker'),
            actions: <Widget>[
              if (hasExpenses)
                IconButton(
                  tooltip: 'Clear all',
                  onPressed: _confirmClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: _index == 0
              ? ExpensesView(store: _store)
              : SummaryView(store: _store),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addExpense,
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int index) =>
                setState(() => _index = index),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.pie_chart_outline),
                selectedIcon: Icon(Icons.pie_chart),
                label: 'Summary',
              ),
            ],
          ),
        );
      },
    );
  }
}
