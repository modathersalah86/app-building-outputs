import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Progress')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    store.isEmpty
                        ? 'Your progress will show up here.'
                        : 'The last seven days at a glance.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (store.isEmpty)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Nothing to track yet',
                    message:
                        'Create a habit and start checking it off. Your weekly progress will appear here.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitFormSheet(context, store),
                  )
                else ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          label: 'This week',
                          value:
                              '${(store.weekCompletionRate() * 100).round()}%',
                          caption: 'completion rate',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Check-ins',
                          value: '${store.weekCheckIns()}',
                          caption: 'in the last 7 days',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _WeekBars(store: store),
                  const SizedBox(height: 16),
                  _HabitBreakdown(store: store),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onGoToToday,
                      icon: const Icon(Icons.today_rounded),
                      label: const Text("Open today's checklist"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<DateTime> days = store.lastDays(7);
    final DateTime today = store.today;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'This week',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Share of habits completed each day.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      fraction: store.completionForDay(day),
                      isToday: day == today,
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
    required this.fraction,
    required this.isToday,
  });

  final DateTime day;
  final double fraction;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (fraction * 100).round();
    final double height = 8 + fraction.clamp(0.0, 1.0) * 92;
    final Color barColor = fraction <= 0
        ? scheme.surfaceContainerHighest
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.4);

    return Semantics(
      label: '${weekdayShort(day)}: $percent percent complete',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Container(
            width: 22,
            height: height,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(8),
              border: isToday
                  ? Border.all(color: scheme.onSurface, width: 2)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<DateTime> days = store.lastDays(7);
    final List<Habit> habits = store.habits;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Habit details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Each habit over the last 7 days.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (int index = 0; index < habits.length; index++) ...<Widget>[
            _HabitWeekRow(habit: habits[index], days: days),
            if (index < habits.length - 1) const SizedBox(height: 20),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: <Widget>[
              _LegendItem(
                filled: true,
                color: scheme.primary,
                label: 'Completed',
              ),
              _LegendItem(
                filled: false,
                color: scheme.outline,
                label: 'Not completed',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int doneCount =
        days.where((DateTime day) => habit.isDoneOn(day)).length;

    return Semantics(
      label: '${habit.name}: $doneCount of ${days.length} days complete',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 18),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$doneCount of ${days.length} days',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final DateTime day in days)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      _DayDot(
                        done: habit.isDoneOn(day),
                        color: habit.color,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weekdayInitial(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.done, required this.color});

  final bool done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : scheme.surfaceContainerHighest,
        border: Border.all(
          color: done ? color : scheme.outlineVariant,
          width: 1.5,
        ),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
          : null,
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.filled,
    required this.color,
    required this.label,
  });

  final bool filled;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
