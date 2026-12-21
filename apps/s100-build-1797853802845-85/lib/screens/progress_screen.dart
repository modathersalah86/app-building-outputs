import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onLogToday,
  });

  final HabitStore store;
  final VoidCallback onLogToday;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          if (store.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to track yet',
                  message: 'Add a habit and your weekly progress will appear here.',
                  actionLabel: 'Create a habit',
                  onAction: () => showAddHabitSheet(context, store),
                ),
              ],
            );
          }

          final days = store.lastSevenDays;
          final now = DateTime.now();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _WeeklySummaryCard(
                weeklyAverage: store.weeklyAverage,
                bestStreak: store.bestStreak,
                totalCheckIns: store.totalCheckIns,
              ),
              const SizedBox(height: 16),
              _WeeklyChartCard(days: days, store: store),
              const SizedBox(height: 16),
              _StreakCard(habits: store.habitsByStreak, now: now),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onLogToday,
                  icon: const Icon(Icons.checklist_rounded),
                  label: Text(
                    store.allDoneToday
                        ? "Review today's checklist"
                        : "Log today's habits",
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.weeklyAverage,
    required this.bestStreak,
    required this.totalCheckIns,
  });

  final double weeklyAverage;
  final int bestStreak;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last 7 days',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(weeklyAverage * 100).round()}%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'average completion',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: weeklyAverage),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.surfaceContainerHighest,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      Icon(Icons.insights_rounded, size: 24, color: scheme.primary),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StatBlock(
                    label: 'Best streak',
                    value: bestStreak == 0
                        ? '0 days'
                        : '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatBlock(
                    label: 'Total check-ins',
                    value: '$totalCheckIns',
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

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.days, required this.store});

  final List<DateTime> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dayKey(DateTime.now());

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('This week', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 12),
                Text(
                  '${store.checkInsThisWeek} check-ins',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      ratio: store.completionOn(day),
                      done: store.completedOn(day),
                      total: store.total,
                      isToday: dayKey(day) == today,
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.ratio,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final double ratio;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasProgress = done > 0;
    final barColor = !hasProgress
        ? scheme.surfaceContainerHighest
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.45);
    final label = shortWeekday(day);
    final description = '${formatLongDate(day)}: $done of $total done';

    return Tooltip(
      message: description,
      child: Semantics(
        label: description,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 10 + ratio * 96,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.habits, required this.now});

  final List<Habit> habits;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Streaks', style: theme.textTheme.titleMedium),
                ),
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 20,
                  color: scheme.tertiary,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Consecutive days checked off.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            for (final habit in habits)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Color.alphaBlend(
                          habit.color.withValues(
                            alpha: theme.brightness == Brightness.dark ? 0.32 : 0.16,
                          ),
                          scheme.surfaceContainerLow,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            habit.isDoneOn(now) ? 'Done today' : 'Not done today',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${habit.streak} ${habit.streak == 1 ? 'day' : 'days'}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: habit.streak > 0
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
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
