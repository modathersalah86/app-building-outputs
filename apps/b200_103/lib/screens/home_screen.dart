import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';
import '../state/expense_store.dart';
import '../utils/format.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/expense_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddExpenseSheet(store: store),
    );
  }

  void _deleteExpense(BuildContext context, Expense expense) {
    final removed = store.remove(expense.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restore(removed),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final visible = store.visibleExpenses;
        final filter = store.filter;
        return Scaffold(
          appBar: AppBar(title: const Text('Expenses')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _SummaryCard(
                    total: store.visibleTotal,
                    count: visible.length,
                    filter: filter,
                  ),
                ),
                _FilterChips(store: store),
                const SizedBox(height: 4),
                Expanded(
                  child: visible.isEmpty
                      ? _EmptyState(filter: filter)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final expense = visible[index];
                            return ExpenseTile(
                              expense: expense,
                              onDelete: () => _deleteExpense(context, expense),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.filter,
  });

  final double total;
  final int count;
  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label =
        filter == null ? 'Total spent' : '${filter!.label} total';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            money(total),
            style: theme.textTheme.displaySmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pluralize(count, 'expense'),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _chip(context, null, 'All', Icons.apps),
          for (final category in ExpenseCategory.values) ...[
            const SizedBox(width: 8),
            _chip(context, category, category.label, category.icon),
          ],
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    ExpenseCategory? category,
    String label,
    IconData icon,
  ) {
    return ChoiceChip(
      selected: store.filter == category,
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onSelected: (_) => store.setFilter(category),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = filter != null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              filtered ? filter!.icon : Icons.receipt_long,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              filtered
                  ? 'No ${filter!.label.toLowerCase()} expenses'
                  : 'No expenses yet',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              filtered
                  ? 'Try another category or add a new expense.'
                  : 'Tap "Add expense" to record your first one.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
