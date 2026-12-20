import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';

const List<String> _weekdayLabels = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String _shortWeekday(DateTime day) => _weekdayLabels[day.weekday - 1];

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final int todayPercent = (store.completionFor(store.today) * 100).round();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Insights',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Your consistency at a glance',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          if (habits.isEmpty)
            EmptyState(
              icon: Icons.insights_outlined,
              title: 'Nothing to measure yet',
              message:
                  'Add a habit and check it off for a few days to see your progress here.',
              actionLabel: 'Create a habit',
              onAction: () => showHabitEditor(context, store),
            )
          else ...<Widget>[
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double cardWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.today,
                        label: 'Done today',
                        value: '$todayPercent%',
                        accent: scheme.primary,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.local_fire_department,
                        label: 'Best streak',
                        value: '${store.bestCurrentStreak()} days',
                        accent: scheme.tertiary,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.task_alt,
                        label: 'Total check-ins',
                        value: '${store.totalCheckIns}',
                        accent: successColor(scheme),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daily completion across all habits',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 160,
                      child: _WeekChart(store: store),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Habit streaks',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            for (final Habit habit in _sortedByStreak(habits))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitInsightRow(
                  habit: habit,
                  streak: store.currentStreak(habit),
                  weekCount: store.doneInLastSevenDays(habit),
                ),
              ),
          ],
        ],
      ),
    );
  }

  List<Habit> _sortedByStreak(List<Habit> habits) {
    final List<Habit> sorted = List<Habit>.of(habits);
    sorted.sort(
      (Habit a, Habit b) => store.currentStreak(b).compareTo(store.currentStreak(a)),
    );
    return sorted;
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: accent, size: 24),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MaterialLocalizations loc = MaterialLocalizations.of(context);
    final List<DateTime> days = store.lastSevenDays;
    final int total = store.habits.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final DateTime day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                label:
                    '${loc.formatFullDate(day)}: ${store.doneCount(day)} of $total habits done',
                child: ExcludeSemantics(
                  child: _DayBar(
                    fraction: store.completionFor(day),
                    isToday: dayKey(day) == dayKey(store.today),
                    label: _shortWeekday(day),
                    theme: theme,
                    scheme: scheme,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.fraction,
    required this.isToday,
    required this.label,
    required this.theme,
    required this.scheme,
  });

  final double fraction;
  final bool isToday;
  final String label;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final double barHeight = fraction <= 0
        ? 0.04
        : (fraction < 0.08 ? 0.08 : fraction);
    final Color barColor = fraction <= 0
        ? scheme.surfaceContainerHighest
        : (isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.55));

    return Column(
      children: <Widget>[
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: barHeight,
              widthFactor: 0.62,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                    bottom: Radius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HabitInsightRow extends StatelessWidget {
  const _HabitInsightRow({
    required this.habit,
    required this.streak,
    required this.weekCount,
  });

  final Habit habit;
  final int streak;
  final int weekCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color habitColor = Color(habit.colorValue);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color displayColor = isDark
        ? Color.lerp(habitColor, Colors.white, 0.45)!
        : habitColor;
    final Color tint = Color.alphaBlend(
      habitColor.withValues(alpha: isDark ? 0.4 : 0.2),
      scheme.surfaceContainerLow,
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$streak day streak · $weekCount of 7 days',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: weekCount / 7,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: displayColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
