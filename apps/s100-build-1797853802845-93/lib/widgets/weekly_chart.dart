import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color success = AppColors.success(theme.brightness);
    final DateTime today = store.today;
    final int total = store.totalToday;

    return Semantics(
      container: true,
      label: 'Habits completed on each of the last seven days',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int offset = 6; offset >= 0; offset -= 1)
            Expanded(
              child: _DayBar(
                day: addDays(today, -offset),
                done: store.doneOn(addDays(today, -offset)),
                total: total,
                isToday: offset == 0,
                success: success,
                scheme: scheme,
                isDark: isDark,
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
    required this.success,
    required this.scheme,
    required this.isDark,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;
  final Color success;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double ratio = total == 0 ? 0 : done / total;
    final bool complete = total > 0 && done == total;
    final Color barColor = complete
        ? success
        : (done > 0
            ? (isToday
                ? scheme.primary
                : scheme.primary.withValues(alpha: isDark ? 0.7 : 0.6))
            : scheme.surfaceContainerHighest);
    final double barHeight = 10 + 102 * ratio;

    return Semantics(
      label:
          '${weekdayShort(day)}: $done of $total habits done${isToday ? ', today' : ''}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 116,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: barHeight),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double height, Widget? child) {
                    return Container(
                      width: 24,
                      height: height,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? Border.all(
                                color: complete
                                    ? success
                                    : scheme.primary.withValues(alpha: 0.9),
                                width: 1.5,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekdayShort(day),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$done/$total',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
