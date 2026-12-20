import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final tone = habit.tone.resolve(scheme, colors);
    final streakLabel = streak > 0
        ? '$streak day${streak == 1 ? '' : 's'} streak'
        : 'Start a streak today';
    final semanticsLabel =
        '${habit.name}. ${completed ? 'Completed' : 'Not completed'}. $streakLabel';

    return Semantics(
      button: true,
      toggled: completed,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Material(
          color: completed
              ? scheme.surfaceContainerHigh
              : scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: completed
                  ? scheme.primary.withValues(alpha: 0.35)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tone.container,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(habit.icon, size: 24, color: tone.onContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.auto_awesome_outlined,
                              size: 16,
                              color: streak > 0
                                  ? colors.amber
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                streakLabel,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: completed ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('done'),
                              size: 20,
                              color: scheme.onPrimary,
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('todo'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
