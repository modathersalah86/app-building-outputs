import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';
import '../widgets/week_bar_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  Future<void> _addHabit(BuildContext context) async {
    final draft = await showHabitEditor(context, store: store);
    if (draft == null || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.addHabit(draft);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = store.activeHabits;
    final hasPaused = store.pausedCount > 0;

    final List<Widget> content = <Widget>[
      Text(
        'A clear view of your last seven days.',
        style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
    ];

    if (active.isEmpty) {
      content.add(
        EmptyState(
          icon: Icons.insights_rounded,
          title: hasPaused
              ? 'Nothing to measure yet'
              : 'Your progress starts here',
          message: hasPaused
              ? 'Resume a habit to start tracking your days again.'
              : 'Add a habit and check in each day to see your progress grow.',
          actionLabel: hasPaused ? 'Manage habits' : 'Add a habit',
          actionIcon: hasPaused ? Icons.tune_rounded : Icons.add_rounded,
          onAction: hasPaused ? onOpenHabits : () => _addHabit(context),
        ),
      );
    } else {
      final days = store.lastDays(7);
      final totalCheckIns = store.totalCheckInsInLastDays(7);
      final possibleCheckIns = store.possibleCheckInsInLastDays(7);
      final completionRate = store.completionRateInLastDays(7);
      final doneToday = store.completedTodayCount;
      final bestStreak = store.bestActiveStreak;

      content.add(
        _OverviewCard(
          rate: completionRate,
          completed: totalCheckIns,
          possible: possibleCheckIns,
        ),
      );
      content.add(const SizedBox(height: 16));
      content.add(_ChartCard(days: days));
      content.add(const SizedBox(height: 16));
      content.add(
        _StatsCard(
          bestStreak: bestStreak,
          doneToday: doneToday,
          activeCount: active.length,
        ),
      );
      content.add(const SizedBox(height: 24));
      content.add(
        Text(
          'Habit consistency',
          style: textTheme.titleMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      content.add(const SizedBox(height: 8));
      content.add(_ConsistencyCard(habits: active, store: store));
      if (hasPaused) {
        content.add(const SizedBox(height: 12));
        content.add(
          Text(
            'Paused habits are not included in progress.',
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        );
      }
      content.add(const SizedBox(height: 20));
      content.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _addHabit(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(children: content),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration(ColorScheme scheme) {
  return BoxDecoration(
    color: scheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: scheme.outlineVariant.withValues(alpha: 0.45),
    ),
  );
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.rate,
    required this.completed,
    required this.possible,
  });

  final double rate;
  final int completed;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final percent = (rate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(scheme),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_view_week_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Last 7 days',
                        style: textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$percent%',
                  style: textTheme.displaySmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$completed of $possible check-ins',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ProgressRing(
            value: rate,
            size: 88,
            strokeWidth: 10,
            color: scheme.primary,
            trackColor: scheme.surfaceContainerHighest,
            textColor: scheme.onSurface,
            semanticLabel: 'Last 7 days completion',
            semanticValue:
                '$percent percent, $completed of $possible check-ins',
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: _cardDecoration(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              Text(
                'Daily completion',
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Today',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeekBarChart(days: days),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.bestStreak,
    required this.doneToday,
    required this.activeCount,
  });

  final int bestStreak;
  final int doneToday;
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(scheme),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _StatBlock(
                icon: Icons.local_fire_department_rounded,
                iconColor: colors.amber,
                label: 'Best streak',
                value: '$bestStreak',
                unit: bestStreak == 1 ? 'day' : 'days',
              ),
            ),
            VerticalDivider(
              width: 25,
              thickness: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
            Expanded(
              child: _StatBlock(
                icon: Icons.task_alt_rounded,
                iconColor: colors.success,
                label: 'Done today',
                value: '$doneToday',
                unit: 'of $activeCount',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: '$label: $value $unit',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 4,
              runSpacing: 2,
              children: <Widget>[
                Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    unit,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.habits, required this.store});

  final List<Habit> habits;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: _cardDecoration(scheme),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (var index = 0; index < habits.length; index++) ...<Widget>[
            if (index > 0)
              Divider(
                indent: 16,
                endIndent: 16,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            _HabitConsistencyRow(habit: habits[index], store: store),
          ],
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final tone = habit.tone.resolve(scheme, colors);
    final count = habit.completionsInLastDays(store.today, 7);
    final rate = habit.completionRateInLastDays(store.today, 7);
    final percent = (rate * 100).round();

    return Semantics(
      label: '${habit.name}: $count of 7 days, $percent percent',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tone.container,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(habit.icon, size: 20, color: tone.onContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: textTheme.titleSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$count of 7 days',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$percent%',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: rate,
                minHeight: 8,
                borderRadius: BorderRadius.circular(999),
                color: tone.accent,
                backgroundColor: scheme.surfaceContainerHighest,
                semanticsLabel: '${habit.name} consistency',
                semanticsValue: '$percent percent',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
