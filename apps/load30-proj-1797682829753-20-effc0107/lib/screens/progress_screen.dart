import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/habit.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final store = HabitScope.of(context);
    final draft = await showHabitEditor(context);
    if (draft == null) return;
    store.addHabit(
      name: draft.name,
      emoji: draft.emoji,
      color: draft.color,
    );
    if (!context.mounted) return;
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final habits = store.habits;

    if (habits.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Progress')),
        body: EmptyState(
          icon: Icons.insights_rounded,
          title: 'Progress starts with one check-in',
          message:
              'Add a habit and check it off. This screen will show your weekly rhythm.',
          actionLabel: 'Add a habit',
          onAction: () => _addHabit(context),
        ),
      );
    }

    final rate = store.completionRateInLastDays(now, 7);
    final checkIns = store.checkInsInLastDays(now, 7);
    final possible = habits.length * 7;
    final percent = (rate * 100).round();
    final days = [
      for (var i = 6; i >= 0; i--) shiftDays(now, -i),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _WeekSummaryCard(
            percent: percent,
            rate: rate,
            checkIns: checkIns,
            possible: possible,
          ),
          const SizedBox(height: 24),
          Text('Last 7 days', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _DayColumn(
                          day: day,
                          done: store.completedOn(day),
                          total: habits.length,
                          isToday: dayKey(day) == dayKey(now),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Habit breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final habit in habits) ...[
            _HabitWeekCard(habit: habit, now: now, days: days),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.percent,
    required this.rate,
    required this.checkIns,
    required this.possible,
  });

  final int percent;
  final double rate;
  final int checkIns;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.secondaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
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
                        'Weekly completion',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Every check-in counts',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSecondaryContainer
                              .withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 10,
                backgroundColor:
                    scheme.onSecondaryContainer.withValues(alpha: 0.14),
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$checkIns of $possible check-ins in the last 7 days',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          weekdayInitial(day),
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 64,
          width: 22,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(11),
            border: isToday
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: FractionallySizedBox(
            heightFactor: ratio,
            child: Container(
              decoration: BoxDecoration(
                color: complete
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$done',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.now,
    required this.days,
  });

  final Habit habit;
  final DateTime now;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weekCount = habit.completionsInLastDays(now, 7);
    final streak = habit.currentStreak(now);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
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
                      Text(habit.name, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        streak > 0
                            ? '$streak day streak'
                            : 'No streak yet',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$weekCount of 7',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _CheckDot(
                        done: habit.isDoneOn(day),
                        color: habit.color,
                        isToday: dayKey(day) == dayKey(now),
                        label: '${weekdayShort(day)} ${day.day}',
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

class _CheckDot extends StatelessWidget {
  const _CheckDot({
    required this.done,
    required this.color,
    required this.isToday,
    required this.label,
  });

  final bool done;
  final Color color;
  final bool isToday;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: done ? '$label, done' : '$label, not done',
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: done ? color : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
          border: isToday && !done
              ? Border.all(color: scheme.primary, width: 2)
              : null,
        ),
      ),
    );
  }
}
