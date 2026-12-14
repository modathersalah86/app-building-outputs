import 'package:flutter/material.dart';

import '../data/expense_store.dart';
import '../models/expense.dart';
import '../widgets/common.dart';

class SummaryView extends StatelessWidget {
  const SummaryView({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final Map<ExpenseCategory, double> totals = store.totalsByCategory;
    if (totals.isEmpty) {
      return const EmptyState(
        icon: Icons.pie_chart_outline,
        title: 'Nothing to summarize',
        message: 'Add a few expenses to see spending by category.',
      );
    }

    final List<MapEntry<ExpenseCategory, double>> entries =
        totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final double maxValue = entries.first.value;
    final ThemeData theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: <Widget>[
        TotalCard(store: store),
        const SizedBox(height: 20),
        Text('Spending by category', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final MapEntry<ExpenseCategory, double> entry in entries)
          _CategoryBreakdown(
            category: entry.key,
            amount: entry.value,
            fraction: maxValue == 0 ? 0 : entry.value / maxValue,
            total: store.total,
          ),
      ],
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({
    required this.category,
    required this.amount,
    required this.fraction,
    required this.total,
  });

  final ExpenseCategory category;
  final double amount;
  final double fraction;
  final double total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int percent = total == 0 ? 0 : (amount / total * 100).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 16,
                  backgroundColor: category.color.withValues(alpha: 0.18),
                  child: Icon(category.icon, size: 16, color: category.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.label,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  formatMoney(amount),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 8,
                color: category.color,
                backgroundColor: category.color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$percent% of spending',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
