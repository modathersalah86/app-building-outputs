import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_scope.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final store = HabitScope.of(context);
    final draft = await showHabitSheet(context);
    if (draft == null) {
      return;
    }
    store.addHabit(name: draft.name, emoji: draft.emoji);
    HapticFeedback.mediumImpact();
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final store = HabitScope.of(context);
    final draft = await showHabitSheet(context, habit: habit);
    if (draft == null) {
      return;
    }
    store.updateHabit(habit.id, name: draft.name, emoji: draft.emoji);
    HapticFeedback.selectionClick();
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final store = HabitScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final index = store.deleteHabit(habit.id);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final completedToday = store.completedOn(DateTime.now());

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('My habits')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (habits.isNotEmpty) ...<Widget>[
                  Text(
                    '${habits.length} habit${habits.length == 1 ? '' : 's'} in your routine',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completedToday checked off today',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.spa_rounded,
                    title: 'No habits yet',
                    message:
                        'Create a simple daily habit and give your day a gentle shape.',
                    actionLabel: 'Create a habit',
                    onAction: () => _addHabit(context),
                  )
                else ...<Widget>[
                  ...habits.map(
                    (habit) => _HabitCard(
                      habit: habit,
                      streak: store.currentStreak(habit),
                      weeklyRate: store.completionRateFor(habit, 7),
                      onEdit: () => _editHabit(context, habit),
                      onDelete: () => _deleteHabit(context, habit),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () => _addHabit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.weeklyRate,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final double weeklyRate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitColors(context, habit.colorIndex);
    final percent = (weeklyRate * 100).round();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.container,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$streak day${streak == 1 ? '' : 's'} streak  •  $percent% this week',
                            maxLines: 2,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<_HabitAction>(
                      tooltip: 'Habit options',
                      onSelected: (action) {
                        switch (action) {
                          case _HabitAction.edit:
                            onEdit();
                            break;
                          case _HabitAction.delete:
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (menuContext) {
                        return <PopupMenuEntry<_HabitAction>>[
                          PopupMenuItem<_HabitAction>(
                            value: _HabitAction.edit,
                            child: Row(
                              children: const <Widget>[
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 12),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem<_HabitAction>(
                            value: _HabitAction.delete,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.delete_outline,
                                  color:
                                      Theme.of(menuContext).colorScheme.error,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    color: Theme.of(
                                      menuContext,
                                    ).colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: weeklyRate,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: accent.onContainer.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
