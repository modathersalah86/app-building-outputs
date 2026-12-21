import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';

/// Streaks and a simple seven day review of every habit.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final habits = store.habits;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          if (habits.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.insights_rounded,
                title: 'Nothing to show yet',
                message:
                    'Add a habit and check it off to see your streaks and weekly progress here.',
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverToBoxAdapter(child: _StatsGrid(store: store)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(child: _WeekCard(store: store)),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final percent = (store.todayProgress * 100).round();
    final streak = store.bestStreak;

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final half = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: half,
              child: _StatCard(
                icon: Icons.today_rounded,
                value: '$percent%',
                label: 'Done today',
              ),
            ),
            SizedBox(
              width: half,
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                value: streak == 1 ? '1 day' : '$streak days',
                label: 'Best streak',
              ),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: _StatCard(
                icon: Icons.calendar_view_week_rounded,
                value: '${store.weekCompletions}',
                label: 'Check-ins in the last 7 days',
              ),
            ),
          ],
        );
      },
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
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 22,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.store});

  final HabitStore store;

  static const List<String> _weekdayLetters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = store.habits;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List<DateTime>.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Each row shows when a habit was checked off.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: Center(
                      child: Text(
                        _weekdayLetters[day.weekday - 1],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < habits.length; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                child: _HabitWeekRow(habit: habits[i], days: days),
              ),
          ],
        ),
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
    final theme = Theme.of(context);
    final success = AppTheme.success(context);
    final onSuccess = AppTheme.onSuccess(context);
    final streak = habit.currentStreak(DateTime.now());
    final streakLabel = streak == 0
        ? 'No streak'
        : '$streak day${streak == 1 ? '' : 's'} streak';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              habit.emoji,
              style: const TextStyle(fontSize: 18),
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                habit.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              streakLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: Center(
                  child: _DayDot(
                    done: habit.isDone(day),
                    success: success,
                    onSuccess: onSuccess,
                  ),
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
    required this.done,
    required this.success,
    required this.onSuccess,
  });

  final bool done;
  final Color success;
  final Color onSuccess;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: done ? 'Done' : 'Not done',
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: done ? success : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: done ? success : theme.colorScheme.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: done
            ? Icon(Icons.check_rounded, size: 16, color: onSuccess)
            : null,
      ),
    );
  }
}
