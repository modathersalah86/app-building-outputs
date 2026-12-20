import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (store.isEmpty) {
      return CustomScrollView(
        key: const PageStorageKey<String>('progress-scroll'),
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.list(
              children: <Widget>[
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to measure yet',
                  message:
                      'Add a habit and check it off to start building your progress story.',
                  actionLabel: 'Open Today',
                  actionIcon: Icons.today_rounded,
                  onAction: onOpenToday,
                ),
              ],
            ),
          ),
        ],
      );
    }

    final today = store.today;
    final days = store.lastSevenDays;
    final weekly = store.weeklyProgress;
    final ratePercent = (store.weeklyCompletionRate * 100).round();
    final bestStreak = store.bestStreak;
    final todayProgress = store.dayProgress(today);
    final positions = <String, int>{
      for (var i = 0; i < store.habits.length; i++) store.habits[i].id: i,
    };
    final habits = List<Habit>.of(store.habits)
      ..sort((a, b) {
        final byTime = a.timeOfDay.order.compareTo(b.timeOfDay.order);
        if (byTime != 0) {
          return byTime;
        }
        return (positions[a.id] ?? 0).compareTo(positions[b.id] ?? 0);
      });

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'A gentle look at your consistency over the last seven days.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: _StatCard(
                        icon: Icons.insights_rounded,
                        label: 'This week',
                        value:
                            weekly.total == 0 ? 'All clear' : '$ratePercent%',
                        caption: weekly.total == 0
                            ? 'No check-ins due yet'
                            : '${weekly.done} of ${weekly.total} check-ins',
                        backgroundColor: scheme.primaryContainer,
                        foregroundColor: scheme.onPrimaryContainer,
                        iconBackgroundColor: scheme.primary,
                        iconForegroundColor: scheme.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        label: 'Best streak',
                        value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                        caption: bestStreak == 0
                            ? 'Check off a habit to begin'
                            : 'Longest run so far',
                        backgroundColor: scheme.tertiaryContainer,
                        foregroundColor: scheme.onTertiaryContainer,
                        iconBackgroundColor: scheme.tertiary,
                        iconForegroundColor: scheme.onTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _WeeklyChartCard(days: days, store: store, today: today),
              const SizedBox(height: 16),
              _TodayCallout(progress: todayProgress),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'By habit',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InfoPill(
                    icon: Icons.list_alt_rounded,
                    label: '${habits.length} total',
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (var index = 0; index < habits.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(height: 12),
                _HabitBreakdownCard(
                  habit: habits[index],
                  days: days,
                  today: today,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpenToday,
                  icon: const Icon(Icons.checklist_rounded),
                  label: const Text('Open Today'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.iconBackgroundColor,
    required this.iconForegroundColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color iconBackgroundColor;
  final Color iconForegroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconForegroundColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({
    required this.days,
    required this.store,
    required this.today,
  });

  final List<DateTime> days;
  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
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
                      'Last 7 days',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Habits completed each day',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  size: 22,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      progress: store.dayProgress(day),
                      isToday: isSameDay(day, today),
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
    required this.progress,
    required this.isToday,
  });

  final DateTime day;
  final ({int done, int total}) progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = progress.total;
    final done = progress.done;
    final ratio = total == 0 ? 0.0 : done / total;
    final dayName = weekdayFullNames[day.weekday - 1];

    return Semantics(
      label: '$dayName, $done of $total habits done',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text(
                '$done',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.64,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    if (ratio > 0)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: ratio),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, animated, _) {
                            return FractionallySizedBox(
                              widthFactor: 0.64,
                              heightFactor: animated.clamp(0.08, 1.0),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.62),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatShortWeekday(day),
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCallout extends StatelessWidget {
  const _TodayCallout({required this.progress});

  final ({int done, int total}) progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final total = progress.total;
    final done = progress.done;
    final remaining = total - done;
    final isComplete = total > 0 && remaining == 0;

    final Color background;
    final Color foreground;
    final Color iconBackground;
    final Color iconForeground;
    final IconData icon;
    final String message;

    if (total == 0) {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
      iconBackground = scheme.secondary;
      iconForeground = scheme.onSecondary;
      icon = Icons.self_improvement_rounded;
      message = 'Nothing is scheduled for today. Enjoy the pause.';
    } else if (isComplete) {
      background = semantic.successContainer;
      foreground = semantic.onSuccessContainer;
      iconBackground = semantic.success;
      iconForeground = semantic.onSuccess;
      icon = Icons.celebration_rounded;
      message = 'Today is complete. Every scheduled habit is checked off.';
    } else {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
      iconBackground = scheme.secondary;
      iconForeground = scheme.onSecondary;
      icon = Icons.lightbulb_outline_rounded;
      message = remaining == 1
          ? 'One habit left today. A small step keeps your streak alive.'
          : '$remaining habits left today. Take them one at a time.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconForeground),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({
    required this.habit,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    var expected = 0;
    var done = 0;
    for (final day in days) {
      if (day.isBefore(habit.createdOn) || !habit.isScheduledOn(day)) {
        continue;
      }
      expected++;
      if (habit.isCompletedOn(day)) {
        done++;
      }
    }
    final percent = expected == 0 ? 0 : (done / expected * 100).round();
    final streak = habit.currentStreak(today);

    final subtitle = expected == 0
        ? 'No check-ins due this week'
        : '$done of $expected this week'
            '${streak > 0 ? ' · $streak-day streak' : ''}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HabitEmojiBadge(emoji: habit.emoji, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (expected > 0) ...<Widget>[
                const SizedBox(width: 8),
                Text(
                  '$percent%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label:
                'Last seven days for ${habit.name}: $done of $expected completed',
            child: ExcludeSemantics(
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      for (final day in days)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _DaySegment(habit: habit, day: day),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      for (final day in days)
                        Expanded(
                          child: Text(
                            weekdayInitials[day.weekday - 1],
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSameDay(day, today)
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                              fontWeight: isSameDay(day, today)
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySegment extends StatelessWidget {
  const _DaySegment({required this.habit, required this.day});

  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scheduled =
        !day.isBefore(habit.createdOn) && habit.isScheduledOn(day);
    final completed = scheduled && habit.isCompletedOn(day);

    final Color color;
    if (completed) {
      color = scheme.primary;
    } else if (scheduled) {
      color = scheme.surfaceContainerHighest;
    } else {
      color = scheme.outlineVariant.withValues(alpha: 0.3);
    }

    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
