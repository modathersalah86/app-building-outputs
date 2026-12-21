import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'habit_icon_badge.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = successColor(context);
    final String streakLabel = streak == 0
        ? 'No streak yet'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, ${completed ? 'done today' : 'not done today'}',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color:
            completed ? scheme.secondaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                HabitIconBadge(habit: habit),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration:
                              completed ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streakLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? success : Colors.transparent,
                    border: Border.all(
                      color: completed ? success : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 160),
                    opacity: completed ? 1 : 0,
                    child: Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: onSuccessColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
