import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAdd,
  });

  final HabitStore store;
  final VoidCallback onAdd;

  void _remove(BuildContext context, Habit habit) {
    final index = store.habits.indexOf(habit);
    HapticFeedback.mediumImpact();
    store.removeHabit(habit);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${habit.name}" removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index: index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return ListView(
      key: const PageStorageKey<String>('habits-list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        Text(
          habits.isEmpty
              ? 'Your routine lives here. Add a habit to get started.'
              : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your daily routine. Tap the menu to remove one.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        if (habits.isEmpty)
          EmptyState(
            emoji: '📝',
            title: 'No habits yet',
            message:
                'Pick a small action you want to do every day. You can always add more later.',
            actionLabel: 'Add your first habit',
            onAction: onAdd,
          )
        else ...<Widget>[
          for (final habit in habits)
            _HabitRow(
              key: ValueKey<String>('manage-${habit.id}'),
              habit: habit,
              streak: habit.streakEndingOn(store.today),
              onDelete: () => _remove(context, habit),
            ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ],
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    super.key,
    required this.habit,
    required this.streak,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = habit.totalCompletions;
    final stats = <String>[
      '$streak day streak',
      '$total ${total == 1 ? 'check-in' : 'check-ins'}',
    ].join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Text(
                habit.emoji,
                style: const TextStyle(fontSize: 21),
                textScaler: TextScaler.noScaling,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Options for ${habit.name}',
              icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
              onSelected: (String value) {
                if (value == 'delete') onDelete();
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.delete_outline_rounded, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(
                        'Delete',
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
