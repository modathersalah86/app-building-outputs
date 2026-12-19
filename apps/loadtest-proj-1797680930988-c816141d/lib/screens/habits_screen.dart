import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    HapticFeedback.mediumImpact();
    final removed = store.removeHabit(habit.id);
    if (removed == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              store.restoreHabit(removed);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = dateOnly(DateTime.now());

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(pinned: true, title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'Shape the small actions that make up your day.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  emoji: '✅',
                  title: 'No habits yet',
                  message:
                      'Add a habit to start building your daily checklist.',
                  actionLabel: 'Add habit',
                  onAction: () => openAddHabitSheet(context, store),
                )
              else ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => openAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(
                    'Your routines (${habits.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ManageHabitTile(
                      habit: habit,
                      today: today,
                      onDelete: () => _deleteHabit(context, habit),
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

class _ManageHabitTile extends StatelessWidget {
  const _ManageHabitTile({
    required this.habit,
    required this.today,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = habit.currentStreak(today);
    final best = habit.bestStreak();
    final total = habit.totalCompletions();

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: ExcludeSemantics(
              child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Best streak: $best day${best == 1 ? '' : 's'} · Completed $total time${total == 1 ? '' : 's'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (current > 0) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    '🔥 $current day${current == 1 ? '' : 's'} running',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Delete ${habit.name}',
            onPressed: onDelete,
            style: IconButton.styleFrom(
              backgroundColor: scheme.errorContainer,
              foregroundColor: scheme.onErrorContainer,
              minimumSize: const Size(48, 48),
            ),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
