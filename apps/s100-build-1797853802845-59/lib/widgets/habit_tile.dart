import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

/// One row of the daily checklist. Completion is shown with an icon, a text
/// status and a checkbox, never with color alone.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = context.appColors;
    final bool done = habit.isDoneOn(date);
    final int streak = habit.currentStreak(date);
    final String streakLabel =
        streak == 0 ? 'no streak yet' : '$streak-day streak';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        checked: done,
        label: '${habit.name}, ${done ? 'done' : 'to do'}, $streakLabel',
        onTap: onToggle,
        child: ExcludeSemantics(
          child: Card(
            color: done
                ? appColors.successContainer.withValues(alpha: 0.5)
                : scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: done
                    ? appColors.success.withValues(alpha: 0.45)
                    : scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done
                            ? appColors.successContainer
                            : scheme.surfaceContainerHighest,
                      ),
                      child: Icon(
                        habit.icon,
                        size: 24,
                        color: done
                            ? appColors.onSuccessContainer
                            : scheme.onSurfaceVariant,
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
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _StatusChip(done: done),
                              _StreakLabel(
                                streak: streak,
                                label: streakLabel,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Checkbox(
                      value: done,
                      onChanged: (_) => onToggle(),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppColors appColors = context.appColors;
    final Color foreground =
        done ? appColors.onSuccessContainer : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
            done ? appColors.successContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            done ? 'Done' : 'To do',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _StreakLabel extends StatelessWidget {
  const _StreakLabel({required this.streak, required this.label});

  final int streak;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_fire_department_outlined,
          size: 16,
          color: streak > 0 ? scheme.primary : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}
