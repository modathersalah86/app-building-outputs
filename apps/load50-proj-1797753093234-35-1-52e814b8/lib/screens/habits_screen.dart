import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_scope.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        emoji: '🌿',
        title: 'No habits yet',
        message:
            'Add a habit and start building a streak today. You can always edit or remove it later.',
        action: FilledButton.icon(
          onPressed: () => showHabitEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New habit'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(
          'Your habits',
          style:
              theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap a habit to edit it. Use the menu to remove it.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _HabitManageCard(store: store, habit: habit),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => showHabitEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New habit'),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  void _handleAction(BuildContext context, _HabitAction action) {
    switch (action) {
      case _HabitAction.edit:
        showHabitEditor(context, habit: habit);
      case _HabitAction.delete:
        HapticFeedback.mediumImpact();
        final messenger = ScaffoldMessenger.of(context);
        final removed = store.removeHabit(habit);
        messenger.showSnackBar(
          SnackBar(
            content: Text('${habit.name} deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => store.restoreHabit(removed.habit, removed.index),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = store.streakFor(habit);
    final streakLabel = streak > 0
        ? (streak == 1 ? '1 day streak' : '$streak day streak')
        : 'No streak yet';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showHabitEditor(context, habit: habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streakLabel · Started ${formatShortDate(habit.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                onSelected: (action) => _handleAction(context, action),
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_HabitAction>>[
                    const PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_rounded, size: 20),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded,
                              size: 20, color: scheme.error),
                          const SizedBox(width: 12),
                          Text('Delete', style: TextStyle(color: scheme.error)),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
