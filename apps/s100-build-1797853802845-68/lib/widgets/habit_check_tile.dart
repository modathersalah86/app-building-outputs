import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.isToday,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final bool isToday;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final status = done
        ? (isToday ? 'Done for today' : 'Done')
        : (isToday ? 'Not checked yet' : 'Not done');

    final label = StringBuffer('${habit.name}, $status');
    if (streak > 0) {
      label.write(', ${streakLabel(streak)}');
    }

    return Semantics(
      container: true,
      button: true,
      checked: done,
      label: label.toString(),
      onTap: () {
        HapticFeedback.selectionClick();
        onToggle();
      },
      child: ExcludeSemantics(
        child: Card(
          color: done
              ? scheme.secondaryContainer.withValues(alpha: 0.62)
              : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: done
                  ? scheme.secondary.withValues(alpha: 0.28)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onToggle();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: done
                          ? scheme.secondaryContainer
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (streak > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 16,
                                  color: palette.warning,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    streakLabel(streak),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? palette.success : Colors.transparent,
                      border: Border.all(
                        color: done ? palette.success : scheme.outline,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey('checked'),
                              size: 22,
                              color: palette.onSuccess,
                            )
                          : const SizedBox(key: ValueKey('unchecked')),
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
