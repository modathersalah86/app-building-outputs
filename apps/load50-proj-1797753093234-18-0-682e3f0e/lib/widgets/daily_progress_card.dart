import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';

class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic =
        theme.extension<AppSemanticColors>() ?? AppSemanticColors.light;
    final double progress = store.todayProgress;
    final int percent = (progress * 100).round();
    final bool allDone = store.hasHabits && progress >= 1;
    final Color progressColor = allDone ? semantic.success : scheme.primary;

    final String footerText;
    if (allDone) {
      footerText = 'Every habit is checked off. Nice work.';
    } else if (!store.hasHabits) {
      footerText = 'Add a habit to start your daily checklist.';
    } else if (store.completedToday == 0) {
      footerText = 'Check off one habit to get started.';
    } else {
      footerText = 'Best active streak: ${store.longestActiveStreak} days';
    }

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        allDone ? 'All done for today' : 'Daily progress',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        store.hasHabits
                            ? '${store.completedToday} of ${store.habits.length} habits checked in'
                            : 'No habits on the checklist yet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: progressColor,
                          semanticsLabel: 'Daily progress',
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (store.hasHabits) ...<Widget>[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: progressColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Icon(
                    allDone
                        ? Icons.check_circle
                        : Icons.local_fire_department_outlined,
                    size: 18,
                    color: progressColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      footerText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
