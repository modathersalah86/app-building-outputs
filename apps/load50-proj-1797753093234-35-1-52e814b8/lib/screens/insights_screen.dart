import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_scope.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.onOpenHabits});

  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (store.totalHabits == 0) {
      return EmptyState(
        emoji: '📊',
        title: 'No insights yet',
        message:
            'Add your first habit to start a streak and see your week at a glance.',
        action: FilledButton.icon(
          onPressed: onOpenHabits,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add a habit'),
        ),
      );
    }

    final today = store.today;
    final done = store.completedToday;
    final total = store.totalHabits;
    final percent = (store.progressToday * 100).round();
    final best = store.bestStreak;
    final ranked = <Habit>[...store.habits]
      ..sort((Habit a, Habit b) =>
          store.streakFor(b).compareTo(store.streakFor(a)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  icon: Icons.today_rounded,
                  label: 'Today',
                  value: '$percent%',
                  caption: '$done of $total habits',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Best streak',
                  value: '$best',
                  caption: best == 1 ? 'day in a row' : 'days in a row',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _WeeklyCard(store: store, today: today),
        const SizedBox(height: 16),
        _StreakCard(store: store, ranked: ranked),
        const SizedBox(height: 16),
        Text(
          'Progress is saved for this session only.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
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
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.store, required this.today});

  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = <DateTime>[
      for (var i = 6; i >= 0; i--) addDays(today, -i),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Last 7 days',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Habits completed each day',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    completed: store.completedOn(day),
                    total: store.totalHabits,
                    isToday: dateKey(day) == dateKey(today),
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
  const _DayBar({
    required this.day,
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int completed;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final ratio = total == 0 ? 0.0 : completed / total;
    final isComplete = total > 0 && completed == total;

    final Color barColor;
    if (isComplete) {
      barColor = palette.success;
    } else if (ratio == 0) {
      barColor = scheme.surfaceContainerHighest;
    } else {
      barColor = scheme.primary.withValues(alpha: 0.35 + ratio * 0.65);
    }

    return Semantics(
      label:
          '${formatLongDate(day)}: $completed of $total habits completed',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 84,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  width: 22,
                  height: 10 + ratio * 74,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayLetter(day),
              style: theme.textTheme.labelSmall?.copyWith(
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
  const _StreakCard({required this.store, required this.ranked});

  final HabitStore store;
  final List<Habit> ranked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Streaks',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Keep the chain going, one day at a time',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < ranked.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            _StreakRow(habit: ranked[i], streak: store.streakFor(ranked[i])),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.streak});

  final Habit habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Text(habit.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: streak > 0 ? scheme.tertiary : scheme.outline,
          ),
          const SizedBox(width: 4),
          Text(
            streak == 1 ? '1 day' : '$streak days',
            style: theme.textTheme.labelLarge?.copyWith(
              color: streak > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
