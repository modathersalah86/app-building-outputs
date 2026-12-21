import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final week = store.lastSevenDays;

        return CustomScrollView(
          key: const Key('progress-screen'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('Progress'),
              actions: [
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: () => showHabitEditorSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'LAST 7 DAYS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Steady beats perfect.',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'See how your checklist is building over the week.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyStateCard(
                      icon: Icons.insights_rounded,
                      title: 'Progress starts with one habit',
                      message:
                          'Add a habit and your weekly view will grow with each check-in.',
                      actionLabel: 'Add a habit',
                      onAction: () => showHabitEditorSheet(context, store),
                    )
                  else ...[
                    _WeeklySummaryCard(
                      rate: store.weekCompletionRate,
                      checkIns: store.weekCheckIns,
                      possibleCheckIns: habits.length * 7,
                      perfectDays: store.weekPerfectDays,
                      bestDay: store.bestDay,
                    ),
                    const SizedBox(height: 24),
                    const _SectionHeading(
                      title: 'Completion by day',
                      caption: 'Each bar shows the share of habits checked off.',
                    ),
                    const SizedBox(height: 12),
                    _WeekChart(days: week, today: store.today),
                    const SizedBox(height: 24),
                    const _SectionHeading(
                      title: 'Habit by habit',
                      caption: 'Consistency over the last seven days.',
                    ),
                    const SizedBox(height: 12),
                    _HabitBreakdown(habits: habits, store: store),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => showHabitEditorSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.checkIns,
    required this.possibleCheckIns,
    required this.perfectDays,
    required this.bestDay,
  });

  final double rate;
  final int checkIns;
  final int possibleCheckIns;
  final int perfectDays;
  final DayProgress? bestDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final percent = (rate * 100).round();
    final bestLabel = bestDay == null ? 'None' : weekdayShort(bestDay!.date);

    return Semantics(
      container: true,
      label:
          'Weekly completion, $percent percent. $checkIns check-ins. $perfectDays perfect days.',
      child: ExcludeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly completion',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$percent%',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            possibleCheckIns == 0
                                ? '$checkIns check-ins this week'
                                : '$checkIns of $possibleCheckIns check-ins',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: rate),
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 9,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  color: palette.success,
                                );
                              },
                            ),
                          ),
                          Icon(
                            Icons.insights_rounded,
                            color: scheme.onSurfaceVariant,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: scheme.outlineVariant.withValues(alpha: 0.7)),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Stat(
                        value: '$checkIns',
                        label: 'Check-ins',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Stat(
                        value: '$perfectDays',
                        label: 'Perfect days',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Stat(
                        value: bestLabel,
                        label: 'Best day',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.caption,
  });

  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          caption,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.today,
  });

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 184,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        isToday: sameDay(day.date, today),
                        primary: scheme.primary,
                        success: palette.success,
                        track: scheme.surfaceContainerHighest,
                        onSurfaceVariant: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _LegendItem(
                  color: palette.success,
                  label: 'All habits done',
                ),
                _LegendItem(
                  color: scheme.primary,
                  label: 'Some progress',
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
    required this.isToday,
    required this.primary,
    required this.success,
    required this.track,
    required this.onSurfaceVariant,
  });

  final DayProgress day;
  final bool isToday;
  final Color primary;
  final Color success;
  final Color track;
  final Color onSurfaceVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label =
        '${weekdayName(day.date)}, ${shortDate(day.date)}: ${day.done} of ${day.total} complete';

    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final fillHeight = constraints.maxHeight * day.ratio;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            width: 24,
                            height: constraints.maxHeight,
                            decoration: BoxDecoration(
                              color: track,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          if (day.ratio > 0)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: 24,
                              height: fillHeight < 8 ? 8 : fillHeight,
                              decoration: BoxDecoration(
                                color: day.isComplete ? success : primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekdayInitial(day.date),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? primary : onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.date.day}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? primary : onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({
    required this.habits,
    required this.store,
  });

  final List<Habit> habits;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var i = 0; i < habits.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(
                    color: scheme.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
              _HabitBreakdownRow(habit: habits[i], store: store),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitBreakdownRow extends StatelessWidget {
  const _HabitBreakdownRow({
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final weeklyCount = store.weeklyCountFor(habit);
    final streak = store.streakFor(habit);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            habit.emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 22),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(habit.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: weeklyCount / 7,
                  minHeight: 6,
                  color: weeklyCount == 7 ? palette.success : scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$weeklyCount of 7 days complete',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (streak > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: palette.warning,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          streakLabel(streak),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
