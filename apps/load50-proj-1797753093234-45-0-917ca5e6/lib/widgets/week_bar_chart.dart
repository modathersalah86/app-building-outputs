import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class WeekBarChart extends StatelessWidget {
  const WeekBarChart({super.key, required this.days});

  final List<DayProgress> days;

  static const List<String> _narrowWeekdays = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  static const List<String> _weekdayNames = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List<Widget>.generate(days.length, (index) {
          final day = days[index];
          final isToday = index == days.length - 1;
          final percent = (day.rate * 100).round();
          final weekdayIndex = day.date.weekday - 1;
          final barFactor = day.rate <= 0 ? 0.035 : day.rate;
          final barColor = day.completed == 0
              ? scheme.surfaceContainerHighest
              : isToday
                  ? scheme.primary
                  : scheme.secondary;
          final semanticsLabel =
              '${_weekdayNames[weekdayIndex]}${isToday ? ', today' : ''}: '
              '$percent percent, ${day.completed} of ${day.total} habits';

          return Expanded(
            child: Semantics(
              label: semanticsLabel,
              child: ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 4,
                    right: index == days.length - 1 ? 0 : 4,
                  ),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 24,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$percent%',
                              style: textTheme.labelSmall?.copyWith(
                                color: isToday
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight:
                                    isToday ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final barHeight = constraints.maxHeight * barFactor;
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _narrowWeekdays[weekdayIndex],
                        style: textTheme.labelMedium?.copyWith(
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
