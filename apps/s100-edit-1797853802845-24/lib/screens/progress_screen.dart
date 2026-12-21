import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_icon_badge.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();
    final DateTime today = HabitStore.dateOnly(now);
    final List<Habit> habits = store.habits;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int index) => today.subtract(Duration(days: 6 - index)),
    );
    final int weekChecks = store.completionsInLastDays(7, now: now);
    final int possible = habits.length * 7;
    final double rate = possible == 0 ? 0 : weekChecks / possible;
    final int bestStreak = store.bestStreak;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Text(
          'Progress',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'A gentle look at the last seven days.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          EmptyStateCard(
            icon: Icons.insights_rounded,
            title: 'No progress yet',
            message:
                'Add a habit to see your week come together, one check at a time.',
            action: FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          )
        else ...<Widget>[
          _WeekSummaryCard(
            rate: rate,
            weekChecks: weekChecks,
            possible: possible,
            bestStreak: bestStreak,
          ),
          const SizedBox(height: 20),
          _WeekChartCard(days: days, store: store, weekChecks: weekChecks),
          const SizedBox(height: 20),
          Text(
            'By habit',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final Habit habit in habits) ...<Widget>[
            _HabitWeekCard(
              habit: habit,
              count: store.completionsForHabitInLastDays(
                habit.id,
                7,
                now: now,
              ),
              streak: store.streakFor(habit.id, now: now),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.rate,
    required this.weekChecks,
    required this.possible,
    required this.bestStreak,
  });

  final double rate;
  final int weekChecks;
  final int possible;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = scheme.onPrimaryContainer;
    final String streakText = bestStreak == 0
        ? 'No streak yet. Today is a good start.'
        : 'Best streak: $bestStreak day${bestStreak == 1 ? '' : 's'}.';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            ProgressRing(
              value: rate,
              size: 88,
              color: foreground,
              trackColor: foreground.withValues(alpha: 0.16),
              center: Text(
                '${(rate * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'This week',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$weekChecks of $possible checks complete',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.88),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    streakText,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.days,
    required this.store,
    required this.weekChecks,
  });

  final List<DateTime> days;
  final HabitStore store;
  final int weekChecks;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = store.habits.length;
    final DateTime today = HabitStore.dateOnly(DateTime.now());

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$weekChecks check${weekChecks == 1 ? '' : 's'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final DateTime day in days)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        count: store.completedOn(day),
                        total: total,
                        isToday: day == today,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.count,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int count;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double fraction = total == 0 ? 0 : count / total;
    final bool full = total > 0 && count == total;
    final Color barColor = count == 0
        ? scheme.surfaceContainerHighest
        : full
            ? successColor(context)
            : scheme.primary;
    final String label = isToday ? 'Now' : shortWeekday(day).substring(0, 1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double maxHeight = constraints.maxHeight;
                final double height = fraction == 0
                    ? 6
                    : (maxHeight * fraction).clamp(6.0, maxHeight);
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    width: 18,
                    height: height,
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.count,
    required this.streak,
  });

  final Habit habit;
  final int count;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = accentOn(context, habit.color);
    final String subtitle = streak == 0
        ? '$count of 7 days this week'
        : '$count of 7 days, $streak day${streak == 1 ? '' : 's'} in a row';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                HabitIconBadge(habit: habit, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$count/7',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: count / 7,
              minHeight: 8,
              color: accent,
              backgroundColor: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
      ),
    );
  }
}
