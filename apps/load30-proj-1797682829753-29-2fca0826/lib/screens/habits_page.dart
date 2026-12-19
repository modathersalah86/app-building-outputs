import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/common.dart';

enum _HabitMenuAction { edit, delete }

/// All habits with their schedule, streak, and check-in totals.
class HabitsPage extends StatelessWidget {
  const HabitsPage({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final ValueChanged<Habit> onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = controller.habits;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Habits'),
                pinned: true,
                actions: <Widget>[
                  if (habits.isNotEmpty)
                    AppBarActionButton(
                      label: 'New habit',
                      icon: Icons.add_rounded,
                      onPressed: onAddHabit,
                    ),
                ],
              ),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'No habits yet',
                    message:
                        'Small steps add up. Create a habit and it will show up on your daily checklist on the days you choose.',
                    action: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  sliver: SliverList.list(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        child: Text(
                          habits.length == 1
                              ? '1 habit in your routine'
                              : '${habits.length} habits in your routine',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      for (final Habit habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitCard(
                            habit: habit,
                            streak: controller.currentStreak(habit),
                            checkIns: habit.completions.length,
                            onEdit: () => onEditHabit(habit),
                            onDelete: () => onDeleteHabit(habit),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.checkIns,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int checkIns;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextStyle? metaStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 2, 12),
          child: Row(
            children: <Widget>[
              HabitIconBadge(habit: habit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      habit.scheduleLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: <Widget>[
                        MetaLabel(
                          icon: Icons.local_fire_department_outlined,
                          text: streakLabel(streak),
                          style: metaStyle,
                        ),
                        MetaLabel(
                          icon: Icons.task_alt_rounded,
                          text: checkIns == 1
                              ? '1 check-in'
                              : '$checkIns check-ins',
                          style: metaStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Options for ${habit.name}',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (_HabitMenuAction action) {
                  switch (action) {
                    case _HabitMenuAction.edit:
                      onEdit();
                    case _HabitMenuAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<_HabitMenuAction>>[
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        const Text('Edit habit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.error,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Delete habit',
                          style: TextStyle(color: scheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
