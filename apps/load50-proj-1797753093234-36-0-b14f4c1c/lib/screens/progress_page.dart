import 'package:flutter/material.dart';

import '../dates.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          if (store.isEmpty) {
            return CustomScrollView(
              slivers: <Widget>[
                const SliverAppBar.large(title: Text('Progress')),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress starts with one check',
                    message:
                        'Add a habit and check it off to see your weekly chart and streaks here.',
                    actionLabel: 'Add a habit',
                    onAction: () => showAddHabitSheet(context, store),
                  ),
                ),
              ],
            );
          }

          final List<Habit> habits = store.habits;
          final List<DayStat> days = store.lastDays(7);
          final DateTime now = DateTime.now();
          final int doneThisWeek = days.fold<int>(
            0,
            (int sum, DayStat day) => sum + day.done,
          );
          final int possibleThisWeek = days.fold<int>(
            0,
            (int sum, DayStat day) => sum + day.total,
          );
          final double weekProgress = possibleThisWeek == 0
              ? 0
              : doneThisWeek / possibleThisWeek;

          return CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    _WeekSummaryCard(
                      progress: weekProgress,
                      done: doneThisWeek,
                      total: possibleThisWeek,
                      allTime: store.totalCheckIns,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _WeekChart(days: days),
                    const SizedBox(height: 24),
                    Text(
                      'Streaks',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _StreakTile(
                          habit: habit,
                          streak: store.streak(habit, now: now),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.progress,
    required this.done,
    required this.total,
    required this.allTime,
  });

  final double progress;
  final int done;
  final int total;
  final int allTime;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = successColorFor(scheme.brightness);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: success,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'This week',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total check-ins completed',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              allTime == 1
                  ? '1 check-in all time. Keep it rolling.'
                  : '$allTime check-ins all time. Keep it rolling.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});

  final List<DayStat> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 168,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final DayStat day in days)
              Expanded(
                child: Semantics(
                  label:
                      '${formatLongDate(day.date)}: ${day.done} of ${day.total} habits',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: LayoutBuilder(
                            builder: (
                              BuildContext context,
                              BoxConstraints constraints,
                            ) {
                              final double progress =
                                  day.progress.clamp(0.0, 1.0);
                              final double barHeight = progress == 0
                                  ? 6
                                  : (constraints.maxHeight * progress)
                                      .clamp(12.0, constraints.maxHeight);
                              final Color barColor = progress == 0
                                  ? scheme.outlineVariant
                                  : day.isToday
                                      ? scheme.primary
                                      : scheme.primaryContainer;
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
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
                          weekdayInitial(day.date),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: day.isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight: day.isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.habit, required this.streak});

  final Habit habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool active = streak > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  active
                      ? (streak == 1
                          ? '1 day in a row'
                          : '$streak days in a row')
                      : 'Check it off to begin a streak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (active)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 18,
                    color: scheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$streak',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onTertiaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'Start today',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
