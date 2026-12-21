import 'package:flutter/material.dart';

import '../theme.dart';

class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.allDone,
  });

  final int completed;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appColors = AppColors.of(context);
    final progress = total == 0 ? 0.0 : completed / total;
    final percent = (progress * 100).round();
    final ringColor = allDone ? appColors.success : scheme.primary;

    final String headline;
    final String supporting;
    if (total == 0) {
      headline = 'Ready when you are';
      supporting = 'Add a habit to start your daily checklist.';
    } else if (allDone) {
      headline = 'All done for today';
      supporting = 'Every habit is checked off. Enjoy the rest of your day.';
    } else if (completed == 0) {
      headline = 'Daily progress';
      supporting = 'Check off your first habit to get started.';
    } else {
      headline = 'Daily progress';
      final left = total - completed;
      supporting = left == 1
          ? '1 habit left to finish the day.'
          : '$left habits left to finish the day.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            label: 'Daily progress, $percent percent',
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 92,
                        height: 92,
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: ringColor,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '$percent%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          Text(
                            '$completed of $total',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  headline,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: allDone ? appColors.success : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  supporting,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
