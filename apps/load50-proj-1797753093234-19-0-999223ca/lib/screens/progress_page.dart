import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/progress_ring.dart';
import '../widgets/weekly_goal_sheet.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Progress'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverToBoxAdapter(
            child: controller.habits.isEmpty
                ? EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress grows here',
                    message:
                        'Add a habit and check it off to see your streak, weekly rhythm and goals.',
                    actionLabel: 'Create a habit',
                    actionIcon: Icons.add_rounded,
                    onAction: () => openHabitEditor(context, controller),
                  )
                : _ProgressContent(controller: controller),
          ),
        ),
      ],
    );
  }
}

class _ProgressContent extends StatelessWidget {
  const _ProgressContent({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    final List<DayStat> stats = controller.recentDays(7);
    final int total = stats.fold<int>(
      0,
      (int sum, DayStat stat) => sum + stat.total,
    );
    final int done = stats.fold<int>(
      0,
      (int sum, DayStat stat) => sum + stat.done,
    );
    final double rate = total == 0 ? 0 : done / total;
    final int goalPercent = controller.weeklyGoalPercent;
    final double goalRatio = controller.weeklyGoalRatio;
    final bool goalMet = total > 0 && rate >= goalRatio;
    final int needed = (goalRatio * total).ceil();
    final int toGo = math.max(0, needed - done);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _WeeklySummaryCard(
          rate: rate,
          done: done,
          total: total,
          goalPercent: goalPercent,
          goalMet: goalMet,
          toGo: toGo,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => openWeeklyGoalSheet(context, controller),
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Adjust weekly goal'),
        ),
        const SizedBox(height: 24),
        _BarChartCard(
          stats: stats,
          goalRatio: goalRatio,
          today: controller.today,
        ),
        const SizedBox(height: 24),
        Text(
          'At a glance',
          style: text.titleMedium?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _StatsRow(
          bestStreak: controller.bestStreak,
          perfectDays: controller.perfectDays(30),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Text(
                'Habit streaks',
                style: text.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Current',
              style: text.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _HabitStreaksCard(streaks: controller.habitStreaks()),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.done,
    required this.total,
    required this.goalPercent,
    required this.goalMet,
    required this.toGo,
  });

  final double rate;
  final int done;
  final int total;
  final int goalPercent;
  final bool goalMet;
  final int toGo;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);

    final int percent = (rate * 100).round();
    final Color accent = goalMet ? semantic.success : colors.primary;

    final String summaryTitle;
    final String summaryBody;
    if (total == 0) {
      summaryTitle = 'Nothing scheduled yet.';
      summaryBody = 'Add a habit for this week to see your rhythm.';
    } else if (goalMet) {
      summaryTitle = 'You hit your $goalPercent% goal.';
      summaryBody = 'Keep the rhythm going. Every check-in counts.';
    } else {
      summaryTitle = '$done of $total check-ins done.';
      summaryBody = toGo == 1
          ? 'One more check-in reaches your $goalPercent% goal.'
          : '$toGo more check-ins to reach your $goalPercent% goal.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: text.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(
                icon:
                    goalMet ? Icons.check_circle_rounded : Icons.flag_outlined,
                label: goalMet ? 'Goal reached' : 'Goal $goalPercent%',
                background: goalMet
                    ? semantic.successContainer
                    : colors.secondaryContainer,
                foreground: goalMet
                    ? semantic.onSuccessContainer
                    : colors.onSecondaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Weekly rhythm',
            style: text.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              ProgressRing(
                value: rate,
                size: 104,
                strokeWidth: 10,
                color: accent,
                trackColor: colors.surfaceContainerHighest,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '$percent%',
                      style: text.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'done',
                      style: text.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      summaryTitle,
                      style: text.titleMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      summaryBody,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (total > 0) ...<Widget>[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 8,
                color: accent,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '$done of $total check-ins',
                    style: text.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Goal $goalPercent%',
                  style: text.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard({
    required this.stats,
    required this.goalRatio,
    required this.today,
  });

  final List<DayStat> stats;
  final double goalRatio;
  final DateTime today;

  static const double _chartHeight = 140;
  static const double _zeroBarHeight = 8;
  static const double _baseBarHeight = 12;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final int goalPercent = (goalRatio * 100).round();
    final double goalLineBottom =
        _baseBarHeight + (_chartHeight - _baseBarHeight) * goalRatio;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Daily follow-through',
            style: text.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Share of scheduled habits checked off each day. The line marks your $goalPercent% goal.',
            style: text.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: _chartHeight,
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: goalLineBottom - 1,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: stats.map((DayStat stat) {
                    final bool isToday = isSameDay(stat.date, today);
                    final Color barColor;
                    if (stat.ratio <= 0) {
                      barColor = colors.surfaceContainerHighest;
                    } else if (stat.ratio >= goalRatio) {
                      barColor = colors.primary;
                    } else {
                      barColor = colors.primary.withValues(alpha: 0.45);
                    }
                    final String barLabel =
                        '${weekdayName(stat.date.weekday)} ${stat.date.day} ${monthName(stat.date.month)}: '
                        '${stat.total == 0 ? 'no habits scheduled' : '${stat.done} of ${stat.total} habits done'}';
                    return Expanded(
                      child: Semantics(
                        label: barLabel,
                        excludeSemantics: true,
                        child: LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final double maxHeight = constraints.maxHeight;
                            final double height = stat.ratio <= 0
                                ? _zeroBarHeight
                                : _baseBarHeight +
                                    (maxHeight - _baseBarHeight) *
                                        stat.ratio.clamp(0.0, 1.0);
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutCubic,
                                width: 22,
                                height: height,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isToday
                                      ? Border.all(
                                          color: colors.onSurface
                                              .withValues(alpha: 0.35),
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: stats.map((DayStat stat) {
              final bool isToday = isSameDay(stat.date, today);
              return Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    children: <Widget>[
                      Text(
                        weekdayInitial(stat.date.weekday),
                        style: text.labelMedium?.copyWith(
                          color: isToday
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${stat.date.day}',
                        style: text.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.bestStreak,
    required this.perfectDays,
  });

  final int bestStreak;
  final int perfectDays;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconBackground: colors.tertiaryContainer,
              iconForeground: colors.onTertiaryContainer,
              value: '$bestStreak',
              label: 'Best streak',
              semanticLabel:
                  'Best streak: $bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.auto_awesome_rounded,
              iconBackground: colors.primaryContainer,
              iconForeground: colors.onPrimaryContainer,
              value: '$perfectDays',
              label: 'Perfect days',
              semanticLabel: 'Perfect days in the last 30 days: $perfectDays',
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
    required this.iconBackground,
    required this.iconForeground,
    required this.value,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String value;
  final String label;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 23, color: iconForeground),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: text.headlineMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStreaksCard extends StatelessWidget {
  const _HabitStreaksCard({required this.streaks});

  final List<HabitStreak> streaks;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int index = 0; index < streaks.length; index++) ...<Widget>[
            if (index > 0) const Divider(indent: 16, endIndent: 16),
            _StreakRow(entry: streaks[index]),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.entry});

  final HabitStreak entry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final Habit habit = entry.habit;
    final int streak = entry.streak;
    final Color streakColor =
        streak > 0 ? colors.tertiary : colors.onSurfaceVariant;
    final String streakLabel = streak == 1 ? '1 day' : '$streak days';

    return Semantics(
      container: true,
      label:
          '${habit.name}. ${habit.scheduleLabel}. Current streak: $streakLabel.',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            HabitIconTile(icon: habit.icon, color: habit.color, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    habit.scheduleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: streakColor,
            ),
            const SizedBox(width: 3),
            Text(
              streakLabel,
              style: text.labelLarge?.copyWith(
                color: streakColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
