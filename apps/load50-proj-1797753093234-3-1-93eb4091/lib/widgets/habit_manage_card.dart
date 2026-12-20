import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

enum _HabitMenuAction { edit, delete }

class HabitManageCard extends StatelessWidget {
  const HabitManageCard({
    super.key,
    required this.habit,
    required this.store,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = store.currentStreak(habit);
    final done = store.completedInLastSevenDays(habit);
    final eligible = store.eligibleDaysInLastSevenDays(habit);
    final ratio = eligible == 0 ? 0.0 : done / eligible;
    final accentContainer = habitAccentContainer(context, habit.colorIndex);

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: accentContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        habit.emoji,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 26, height: 1.0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          if (habit.cue.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              habit.cue,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 18,
                                color: streak > 0
                                    ? scheme.tertiary
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  streak > 0
                                      ? '$streak day${streak == 1 ? '' : 's'} streak'
                                      : 'Start a streak today',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<_HabitMenuAction>(
                    tooltip: 'More options for ${habit.name}',
                    icon: const Icon(Icons.more_vert_rounded),
                    position: PopupMenuPosition.under,
                    onSelected: (action) {
                      if (action == _HabitMenuAction.edit) {
                        onEdit();
                      } else {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) {
                      return [
                        const PopupMenuItem(
                          value: _HabitMenuAction.edit,
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 22),
                              SizedBox(width: 12),
                              Text('Edit habit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: _HabitMenuAction.delete,
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 22,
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
                      ];
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(999),
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                        semanticsLabel: '${habit.name} consistency',
                        semanticsValue: '$done of $eligible days',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$done of $eligible ${eligible == 1 ? 'day' : 'days'}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
