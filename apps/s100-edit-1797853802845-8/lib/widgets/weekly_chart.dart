import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> _weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> _weekdayFullNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = store.lastSevenDays;
    final todayKey = dayKey(store.today);

    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: days.map((DateTime day) {
          final ratio = store.completionForDay(day).clamp(0.0, 1.0).toDouble();
          final done = store.completionsOn(day);
          final total = store.totalHabits;
          final isToday = dayKey(day) == todayKey;
          final weekdayIndex = day.weekday - 1;

          return Expanded(
            child: Semantics(
              label:
                  '${_weekdayFullNames[weekdayIndex]}, $done of $total habits done',
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: LayoutBuilder(
                          builder:
                              (BuildContext context, BoxConstraints constraints) {
                            final maxHeight = constraints.maxHeight;
                            final fillHeight = ratio == 0
                                ? 0.0
                                : (maxHeight * ratio)
                                    .clamp(6.0, maxHeight)
                                    .toDouble();
                            return Stack(
                              alignment: Alignment.bottomCenter,
                              children: <Widget>[
                                Container(
                                  width: 22,
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                if (fillHeight > 0)
                                  Container(
                                    width: 22,
                                    height: fillHeight,
                                    decoration: BoxDecoration(
                                      color: isToday
                                          ? scheme.primary
                                          : scheme.primary.withValues(alpha: 0.72),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _weekdayLetters[weekdayIndex],
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${day.day}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
