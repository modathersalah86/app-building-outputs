import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      store.removeHabit(habit);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Habit deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Habits'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits yet',
                  message:
                      'Create a daily habit and start building your checklist.',
                  actionLabel: 'Create a habit',
                  onAction: () => showHabitEditor(context),
                )
              else ...<Widget>[
                Text(
                  'Your daily checklist',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap a habit to edit it. Check-ins happen on the Today tab.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditor(context),
                    icon: const Icon(Icons.add),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 24),
                for (final Habit habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _HabitManageTile(
                      habit: habit,
                      onEdit: () => showHabitEditor(context, habit: habit),
                      onDelete: () => _confirmDelete(context, habit),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = habit.totalCompletions;
    final int best = habit.longestStreak();
    final String subtitle = total == 0
        ? 'No check-ins yet'
        : '$total check-in${total == 1 ? '' : 's'} · best $best day${best == 1 ? '' : 's'}';

    return Card(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(habit.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete ${habit.name}',
                icon: Icon(Icons.delete_outline, color: scheme.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
