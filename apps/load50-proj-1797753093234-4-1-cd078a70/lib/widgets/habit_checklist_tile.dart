import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'habit_badge.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = AppColors.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool done = habit.isCompletedOn(today);
    final int streak = habit.currentStreak(today);
    final String streakText = streak == 0
        ? 'Ready to begin'
        : '$streak ${streak == 1 ? 'day' : 'days'} in a row';
    final Color background = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: isDark ? 0.20 : 0.07),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final Color borderColor = done
        ? scheme.primary.withValues(alpha: 0.55)
        : scheme.outlineVariant.withValues(alpha: 0.45);

    return Semantics(
      button: true,
      toggled: done,
      label:
          '${habit.name}, ${done ? 'done today' : 'not done today'}, $streakText',
      onTap: onToggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor,
            width: done ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                            decorationColor: scheme.onSurfaceVariant,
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
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<String>('done'),
                              color: scheme.onPrimary,
                              size: 28,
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
