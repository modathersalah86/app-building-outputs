import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_format.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.habit,
    required this.days,
  });

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final streak = habit.currentStreak(today);
    final weeklyCount = habit.completionsInLast(today, 7);
    final hasStreak = streak > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child:
                      Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        weeklyCount == 1
                            ? '1 check-in in the last 7 days'
                            : '$weeklyCount check-ins in the last 7 days',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: streak == 1 ? '1 day streak' : '$streak day streak',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: hasStreak
                          ? scheme.tertiaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 18,
                          color: hasStreak
                              ? scheme.onTertiaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$streak',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: hasStreak
                                ? scheme.onTertiaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: Semantics(
                      label:
                          '${weekdayName(day)}: ${habit.isCompletedOn(day) ? 'done' : 'not done'}',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          Text(
                            weekdayInitial(day),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: dateOnly(day) == today
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: dateOnly(day) == today
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: habit.isCompletedOn(day)
                                  ? habit.color
                                  : scheme.surfaceContainerHighest,
                              border: habit.isCompletedOn(day)
                                  ? null
                                  : Border.all(color: scheme.outlineVariant),
                            ),
                            alignment: Alignment.center,
                            child: habit.isCompletedOn(day)
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: ThemeData.estimateBrightnessForColor(
                                              habit.color,
                                            ) ==
                                            Brightness.dark
                                        ? Colors.white
                                        : Colors.black87,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
