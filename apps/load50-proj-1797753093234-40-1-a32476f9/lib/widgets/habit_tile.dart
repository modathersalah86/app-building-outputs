import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isCompletedOn(today);
    final streak = habit.currentStreak(today);
    final checkForeground =
        ThemeData.estimateBrightnessForColor(habit.color) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}, ${done ? 'done today' : 'not done today'}',
      child: Card(
        color: done
            ? Color.alphaBlend(
                habit.color.withValues(alpha: 0.14),
                scheme.surfaceContainerLow,
              )
            : scheme.surfaceContainerLow,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: done ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        done
                            ? (streak > 1 ? '$streak day streak' : 'Done today')
                            : (streak > 0
                                ? '$streak day streak, tap to check off'
                                : 'Tap to check off'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? habit.color : Colors.transparent,
                    border: Border.all(
                      color: done ? habit.color : scheme.outline,
                      width: 1.6,
                    ),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded,
                          size: 24, color: checkForeground)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
