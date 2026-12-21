import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_labels.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.stats});

  final List<DayStat> stats;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int totalDone =
        stats.fold<int>(0, (int sum, DayStat stat) => sum + stat.done);
    final DateTime now = DateTime.now();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily check-ins',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$totalDone total',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: stats.map((DayStat stat) {
                final bool today = isSameDay(stat.date, now);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '${stat.done}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: today
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                today ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: LayoutBuilder(
                              builder:
                                  (BuildContext context, BoxConstraints box) {
                                final double ratio =
                                    stat.total == 0 ? 0 : stat.ratio;
                                final double height =
                                    6 + (box.maxHeight - 6) * ratio;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOutCubic,
                                  height: height,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: today
                                        ? scheme.primary
                                        : scheme.primary
                                            .withValues(alpha: 0.42),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          weekdayShort(stat.date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: today
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                today ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
