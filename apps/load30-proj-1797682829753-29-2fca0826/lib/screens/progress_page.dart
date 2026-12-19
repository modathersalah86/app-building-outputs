import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/common.dart';

/// Weekly overview: completion rate, best streak, daily breakdown, and a
/// per-habit summary for the rolling last seven days.
class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.controller,
    required this.onCheckIn,
    required this.onAddHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onCheckIn;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = controller.habits;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Progress'),
                pinned: true,
                actions: <Widget>[
                  if (habits.isNotEmpty)
                    AppBarActionButton(
                      label: 'Check in',
                      icon: Icons.fact_check_outlined,
                      onPressed: onCheckIn,
                    ),
                ],
              ),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress starts with one check-in',
                    message:
                        'Add a habit and check it off each day. Your weekly rhythm, best streak, and daily breakdown will show up here.',
                    action: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  sliver: SliverList.list(
                    children: <Widget>[
                      _WeeklySummaryCard(
                        rate: controller.weeklyRate,
                        completed: controller.weeklyCompleted,
                        scheduled: controller.weeklyScheduled,
                        bestStreak: controller.bestStreakOverall,
                        habitCount: habits.length,
                      ),
                      const SizedBox(height: 24),
                      _WeeklyBreakdownCard(
                        days: controller.weeklyDays,
                        today: controller.today,
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        child: Text(
                          'Habit by habit',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final Habit habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitProgressCard(
                            habit: habit,
                            stat: controller.weeklyFor(habit),
                            streak: controller.currentStreak(habit),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.completed,
    required this.scheduled,
    required this.bestStreak,
    required this.habitCount,
  });

  final double rate;
  final int completed;
  final int scheduled;
  final int bestStreak;
  final int habitCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (rate * 100).round();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly rate',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$percent%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed of $scheduled check-ins in the last 7 days',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 30,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _StatBlock(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Best streak',
                  value: '$bestStreak',
                  unit: bestStreak == 1 ? 'day' : 'days',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBlock(
                  icon: Icons.track_changes_rounded,
                  label: 'Being tracked',
                  value: '$habitCount',
                  unit: habitCount == 1 ? 'habit' : 'habits',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 18, color: scheme.primary),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: value,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: ' $unit',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyBreakdownCard extends StatelessWidget {
  const _WeeklyBreakdownCard({required this.days, required this.today});

  final List<DayCompletion> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Daily breakdown',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Completed out of scheduled, last 7 days',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final DayCompletion day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    isToday: dayKey(day.date) == dayKey(today),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayCompletion day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final bool hasScheduled = day.hasScheduled;
    final String countText =
        hasScheduled ? '${day.completed}/${day.scheduled}' : '';
    final String weekdayName = weekdayLong(day.date.weekday);
    final String weekdayLetter = weekdayName.substring(0, 1);
    final String semanticLabel = hasScheduled
        ? '$weekdayName: ${day.completed} of ${day.scheduled} completed'
            '${isToday ? ', today' : ''}'
        : '$weekdayName: nothing scheduled${isToday ? ', today' : ''}';

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 22,
            width: double.infinity,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  countText,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 22,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.bottomCenter,
            child: day.ratio <= 0
                ? const SizedBox.shrink()
                : FractionallySizedBox(
                    heightFactor: day.ratio.clamp(0.0, 1.0),
                    widthFactor: 1,
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isToday
                            ? scheme.primary
                            : scheme.primary.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: isToday
                ? BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: Text(
              weekdayLetter,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.stat,
    required this.streak,
  });

  final Habit habit;
  final HabitWeeklyStat stat;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextStyle? metaStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    final String summary = stat.scheduled == 0
        ? 'Nothing scheduled yet'
        : '${stat.completed} of ${stat.scheduled} this week';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitIconBadge(habit: habit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        MetaLabel(
                          icon: Icons.check_circle_outline_rounded,
                          text: summary,
                          style: metaStyle,
                        ),
                        MetaLabel(
                          icon: Icons.local_fire_department_outlined,
                          text: streakLabel(streak),
                          style: metaStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${stat.percent}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: stat.ratio,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
