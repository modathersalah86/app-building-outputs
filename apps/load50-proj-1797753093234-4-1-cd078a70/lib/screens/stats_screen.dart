import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_badge.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;
        if (habits.isEmpty) {
          return EmptyState(
            icon: Icons.auto_graph_rounded,
            title: 'Progress takes a little time',
            message:
                'Add a habit and start checking it off. Your weekly rhythm will appear here.',
            actionLabel: 'Add a habit',
            onAction: onAddHabit,
          );
        }

        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime today = dateOnly(DateTime.now());
        final int doneToday = store.doneOn(today);
        final double weeklyRate = store.completionRateForDays(today, 7);
        final int bestStreak = store.bestCurrentStreak(today);
        final List<DateTime> days = <DateTime>[
          for (int index = 0; index < 7; index += 1)
            DateTime(today.year, today.month, today.day - (6 - index)),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Text(
              'This week at a glance',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'A clear view of your daily checklist over the last seven days.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            _StatsGrid(
              doneToday: doneToday,
              total: habits.length,
              weeklyRate: weeklyRate,
              bestStreak: bestStreak,
            ),
            const SizedBox(height: 16),
            _WeekCard(habits: habits, days: days, today: today),
            const SizedBox(height: 16),
            _RhythmCard(store: store, days: days, today: today),
          ],
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.doneToday,
    required this.total,
    required this.weeklyRate,
    required this.bestStreak,
  });

  final int doneToday;
  final int total;
  final double weeklyRate;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppColors appColors = AppColors.of(context);
    final Widget todayCard = _StatCard(
      icon: Icons.today_rounded,
      color: scheme.primary,
      label: 'Today',
      value: '$doneToday/$total',
      caption: 'habits checked off',
    );
    final Widget weekCard = _StatCard(
      icon: Icons.trending_up_rounded,
      color: appColors.success,
      label: '7 day rate',
      value: '${(weeklyRate * 100).round()}%',
      caption: 'of check-ins complete',
    );
    final Widget streakCard = _StatCard(
      icon: Icons.local_fire_department_rounded,
      color: appColors.warm,
      label: 'Best streak',
      value: '$bestStreak',
      caption: bestStreak == 1 ? 'day in a row' : 'days in a row',
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 12;
        if (constraints.maxWidth >= 600) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: todayCard),
                const SizedBox(width: gap),
                Expanded(child: weekCard),
                const SizedBox(width: gap),
                Expanded(child: streakCard),
              ],
            ),
          );
        }
        return Column(
          children: <Widget>[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: todayCard),
                  const SizedBox(width: gap),
                  Expanded(child: weekCard),
                ],
              ),
            ),
            const SizedBox(height: gap),
            _StreakCard(bestStreak: bestStreak, color: appColors.warm),
          ],
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.bestStreak, required this.color});

  final int bestStreak;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.local_fire_department_rounded,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Best streak',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 6,
                  children: <Widget>[
                    Text(
                      '$bestStreak',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        bestStreak == 1 ? 'day in a row' : 'days in a row',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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
    required this.color,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.habits,
    required this.days,
    required this.today,
  });

  final List<Habit> habits;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MaterialLocalizations localizations =
        MaterialLocalizations.of(context);
    final List<String> narrowWeekdays = localizations.narrowWeekdays;
    final String range =
        '${localizations.formatShortMonthDay(days.first)} to ${localizations.formatShortMonthDay(days.last)}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Habit by habit',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            range,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          for (int index = 0; index < habits.length; index += 1) ...<Widget>[
            const SizedBox(height: 18),
            _HabitWeekRow(
              habit: habits[index],
              days: days,
              today: today,
              narrowWeekdays: narrowWeekdays,
            ),
            if (index != habits.length - 1) ...<Widget>[
              const SizedBox(height: 18),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            ],
          ],
        ],
      ),
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({
    required this.habit,
    required this.days,
    required this.today,
    required this.narrowWeekdays,
  });

  final Habit habit;
  final List<DateTime> days;
  final DateTime today;
  final List<String> narrowWeekdays;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitAccentColors accent = habitAccentOf(context, habit.accentIndex);
    final int weekDone = habit.completionsInLastDays(today, 7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            HabitBadge(habit: habit, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$weekDone/7',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            for (final DateTime day in days)
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      narrowWeekdays[day.weekday % 7],
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _isSameDay(day, today)
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: _isSameDay(day, today)
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _DayDot(
                      habit: habit,
                      day: day,
                      accent: accent,
                      isToday: _isSameDay(day, today),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.habit,
    required this.day,
    required this.accent,
    required this.isToday,
  });

  final Habit habit;
  final DateTime day;
  final HabitAccentColors accent;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = habit.isCompletedOn(day);
    final String dateLabel =
        MaterialLocalizations.of(context).formatMediumDate(day);
    return Semantics(
      label:
          '$dateLabel${isToday ? ', today' : ''}: ${done ? 'done' : 'not done'}',
      child: SizedBox(
        width: 34,
        height: 34,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? accent.color : Colors.transparent,
            border: Border.all(
              color: done
                  ? accent.color
                  : (isToday ? scheme.primary : scheme.outlineVariant),
              width: isToday ? 2 : 1.5,
            ),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 20, color: accent.onColor)
              : null,
        ),
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({
    required this.store,
    required this.days,
    required this.today,
  });

  final HabitStore store;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = store.habitCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Daily rhythm',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'How much of your checklist got done each day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          for (int index = 0; index < days.length; index += 1)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == days.length - 1 ? 0 : 12,
              ),
              child: _RhythmRow(
                day: days[index],
                done: store.doneOn(days[index]),
                total: total,
                isToday: _isSameDay(days[index], today),
              ),
            ),
        ],
      ),
    );
  }
}

class _RhythmRow extends StatelessWidget {
  const _RhythmRow({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String weekday = MaterialLocalizations.of(context)
        .formatMediumDate(day)
        .split(',')
        .first;
    final double value = total == 0 ? 0 : done / total;

    return Row(
      children: <Widget>[
        SizedBox(
          width: 46,
          child: Text(
            weekday,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            borderRadius: BorderRadius.circular(99),
            backgroundColor: scheme.surfaceContainerHighest,
            color: isToday ? scheme.primary : scheme.tertiary,
            semanticsLabel: '$weekday completion, $done of $total habits',
            semanticsValue: '${(value * 100).round()}',
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 36,
          child: Text(
            '$done/$total',
            textAlign: TextAlign.right,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
