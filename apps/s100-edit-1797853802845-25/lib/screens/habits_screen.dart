import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(
    BuildContext context,
    Habit habit,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${habit.name}"?'),
        content: const Text(
          'Its check-in history will be removed too. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      store.removeHabit(habit);
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Deleted ${habit.name}')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = DateTime.now();

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Habits'),
          actions: [
            IconButton(
              onPressed: () => showAddHabitSheet(context, store),
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add habit',
            ),
            const SizedBox(width: 8),
          ],
        ),
        if (habits.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.auto_awesome_rounded,
                title: 'No habits to manage',
                message:
                    'Create a habit and it will show up on your daily checklist.',
                actionLabel: 'Add a habit',
                onAction: () => showAddHabitSheet(context, store),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                Card(
                  color: scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Icon(Icons.tune_rounded, color: scheme.primary),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            habits.length == 1
                                ? '1 habit on your checklist'
                                : '${habits.length} habits on your checklist',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final habit in habits) ...[
                  HabitTile(
                    habit: habit,
                    done: habit.isDone(today),
                    streak: habit.currentStreak(today),
                    onToggle: () {
                      final willBeDone = !habit.isDone(today);
                      store.toggle(habit, today);
                      if (willBeDone) {
                        HapticFeedback.mediumImpact();
                      } else {
                        HapticFeedback.selectionClick();
                      }
                    },
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a habit'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
