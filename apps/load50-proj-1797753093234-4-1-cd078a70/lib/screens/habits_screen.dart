import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_badge.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, remove }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;
        if (habits.isEmpty) {
          return EmptyState(
            icon: Icons.checklist_rounded,
            title: 'Start with one small habit',
            message:
                'Add something you want to do every day. It will show up on your daily checklist.',
            actionLabel: 'Add a habit',
            onAction: onAddHabit,
          );
        }

        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Text(
              'Your daily routine',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} on your checklist. Tap a habit to make changes.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ),
            const SizedBox(height: 20),
            for (int index = 0; index < habits.length; index += 1)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == habits.length - 1 ? 0 : 12,
                ),
                child: _HabitRow(habit: habits[index], store: store),
              ),
          ],
        );
      },
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  void _showEditor(BuildContext context) {
    showHabitEditor(context, store: store, habit: habit);
  }

  void _remove(BuildContext context) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ({Habit habit, int index})? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${removed.habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.restoreHabit(removed.habit, removed.index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = AppColors.of(context);
    final int streak = habit.currentStreak(DateTime.now());
    final String streakText = streak == 0
        ? 'Start a new streak today'
        : '$streak ${streak == 1 ? 'day' : 'days'} in a row';

    return Card(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showEditor(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
            child: Row(
              children: <Widget>[
                HabitBadge(habit: habit, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.flag_rounded,
                            size: 16,
                            color: streak > 0
                                ? appColors.warm
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streakText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'Habit options',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (_HabitAction action) {
                    if (action == _HabitAction.edit) {
                      _showEditor(context);
                    } else {
                      _remove(context);
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<_HabitAction>>[
                      const PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.edit_rounded),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.remove,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.delete_outline_rounded,
                              color: scheme.error,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Remove',
                              style: TextStyle(color: scheme.error),
                            ),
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
      ),
    );
  }
}
