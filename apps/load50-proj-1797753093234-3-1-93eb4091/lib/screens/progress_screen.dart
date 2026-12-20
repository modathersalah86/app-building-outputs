import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.onReviewToday,
    required this.onAddHabit,
  });

  final VoidCallback onReviewToday;
  final Future<void> Function() onAddHabit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;
    final week = store.lastSevenDays();
    final totalDone = week.fold<int>(0, (sum, day) => sum + day.completed);
    final totalEligible = week.fold<int>(0, (sum, day) => sum + day.total);
    final overall = totalEligible == 0 ? 0.0 : totalDone / totalEligible;
    final perfectDays = week.where((day) => day.isPerfect).length;
    final todayDone = store.completedCountOn(store.today);
    final todayTotal = store.totalOn(store.today);

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Progress grows one day at a time',
                  message:
                      'Add a habit to start tracking your daily rhythm and streaks.',
                  action: FilledButton.icon(
                    onPressed: () {
                      onAddHabit();
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                )
              else ...[
                _OverviewCard(
                  percent: (overall * 100).round(),
                  done: totalDone,
                  eligible: totalEligible,
                  overall: overall,
                ),
                const SizedBox(height: 16),
                _StatsRow(
                  bestStreak: store.bestStreak,
                  todayDone: todayDone,
                  todayTotal: todayTotal,
                ),
                const SizedBox(height: 16),
                _WeeklyChartCard(
                  week: week,
                  today: store.today,
                  perfectDays: perfectDays,
                ),
                const SizedBox(height: 16),
                _ConsistencyCard(habits: habits, store: store),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onReviewToday,
                    icon: const Icon(Icons.checklist_rounded),
                    label: const Text("Open today's checklist"),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.percent,
    required this.done,
    required this.eligible,
    required this.overall,
  });

  final int percent;
  final int done;
  final int eligible;
  final double overall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last 7 days',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$percent%',
            style: theme.textTheme.displayMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$done of $eligible check-offs completed across your habits.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: overall,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            color: scheme.onPrimaryContainer,
            backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
            semanticsLabel: 'Seven day completion rate',
            semanticsValue: '$percent percent',
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.bestStreak,
    required this.todayDone,
    required this.todayTotal,
  });

  final int bestStreak;
  final int todayDone;
  final int todayTotal;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.local_fire_department_rounded,
              value: '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
              label: 'Best streak',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.task_alt_rounded,
              value: '$todayDone of $todayTotal',
              label: 'Done today',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({
    required this.week,
    required this.today,
    required this.perfectDays,
  });

  final List<DayProgress> week;
  final DateTime today;
  final int perfectDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily rhythm',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$perfectDays of the last 7 days were checked off in full.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 164,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in week)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      isToday: dateKey(day.date) == dateKey(today),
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.isToday,
  });

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final label =
        '${formatFullDate(day.date)}, ${day.completed} of ${day.total} habits completed';

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxHeight = constraints.maxHeight;
                      final rawWidth = constraints.maxWidth;
                      final barWidth = rawWidth < 26 ? rawWidth : 26.0;
                      return Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            width: barWidth,
                            height: maxHeight,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: day.ratio),
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              if (day.ratio == 0) {
                                return const SizedBox.shrink();
                              }
                              var fillHeight = maxHeight * value;
                              if (fillHeight < 10) fillHeight = 10;
                              if (fillHeight > maxHeight) {
                                fillHeight = maxHeight;
                              }
                              return Container(
                                width: barWidth,
                                height: fillHeight,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  formatWeekdayNarrow(day.date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.date.day}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isToday ? scheme.primary : scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 6,
                  child: Center(
                    child: isToday
                        ? Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.habits,
    required this.store,
  });

  final List<Habit> habits;
  final HabitStore store;

  double _ratioFor(Habit habit) {
    final eligible = store.eligibleDaysInLastSevenDays(habit);
    if (eligible == 0) return 0;
    return store.completedInLastSevenDays(habit) / eligible;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sorted = [...habits]..sort((a, b) {
        return _ratioFor(b).compareTo(_ratioFor(a));
      });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit consistency',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Check-offs over the last 7 days.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < sorted.length; index++) ...[
            if (index > 0) const Divider(),
            _ConsistencyRow(habit: sorted[index], store: store),
          ],
        ],
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = store.completedInLastSevenDays(habit);
    final eligible = store.eligibleDaysInLastSevenDays(habit);
    final ratio = eligible == 0 ? 0.0 : done / eligible;
    final accentContainer = habitAccentContainer(context, habit.colorIndex);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                habit.emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 22, height: 1.0),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(999),
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                  semanticsLabel: '${habit.name} consistency',
                  semanticsValue: '$done of $eligible days',
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$done/$eligible',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
