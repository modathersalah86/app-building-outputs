import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak(today);
    final streakLabel = streak > 0
        ? '🔥 $streak day${streak == 1 ? '' : 's'} streak'
        : 'Start a streak today';

    final foreground = completed ? scheme.onSecondaryContainer : scheme.onSurface;
    final supporting = completed
        ? scheme.onSecondaryContainer.withValues(alpha: 0.78)
        : scheme.onSurfaceVariant;

    return MergeSemantics(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: completed
              ? scheme.secondaryContainer
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: completed
                ? scheme.secondaryContainer
                : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: completed
                            ? scheme.surface.withValues(alpha: 0.82)
                            : scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: ExcludeSemantics(
                        child: Text(
                          habit.emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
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
                              color: foreground,
                              fontWeight: FontWeight.w600,
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: supporting,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            streakLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: supporting,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Checkbox(
                      value: completed,
                      onChanged: (_) => onToggle(),
                      shape: const CircleBorder(),
                      side: BorderSide(color: scheme.outline, width: 1.8),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
