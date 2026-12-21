import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/week_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final List<Habit> habits = store.habits;
          final List<DayStat> stats = store.lastSevenDays();
          final int weeklyDone = stats.fold<int>(
            0,
            (int sum, DayStat stat) => sum + stat.done,
          );

          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: <Widget>[
                Text(
                  'Your momentum',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'A gentle look at the routines you have kept this week.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress starts with one habit',
                    message:
                        'Add a daily habit and your weekly check-ins will appear here.',
                    actionLabel: 'Add your first habit',
                    onAction: onAddHabit,
                  ),
                ] else ...<Widget>[
                  _SummaryCard(
                    doneToday: store.completedToday,
                    totalToday: habits.length,
                    weeklyDone: weeklyDone,
                    bestStreak: store.bestStreak,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onGoToToday,
                    icon: const Icon(Icons.checklist_rounded),
                    label: const Text('Go to today checklist'),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  WeekChart(stats: stats),
                  const SizedBox(height: 24),
                  Text(
                    'Streaks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StreakCard(habits: habits),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.doneToday,
    required this.totalToday,
    required this.weeklyDone,
    required this.bestStreak,
  });

  final int doneToday;
  final int totalToday;
  final int weeklyDone;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double progress = totalToday == 0 ? 0 : doneToday / totalToday;
    final bool allDone = totalToday > 0 && doneToday == totalToday;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: allDone ? successColor(context) : scheme.primary,
                      ),
                    ),
                    Text(
                      '$doneToday/$totalToday',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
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
                      'Today',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      allDone
                          ? 'Every habit is checked off.'
                          : '$doneToday of $totalToday habits checked off.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: scheme.outlineVariant, height: 1),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatTile(
                  value: '$weeklyDone',
                  label: 'This week',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: scheme.outlineVariant,
              ),
              Expanded(
                child: _StatTile(
                  value: '$bestStreak',
                  label: 'Best streak',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: scheme.outlineVariant,
              ),
              Expanded(
                child: _StatTile(
                  value:
                      '${doneToday == totalToday ? '100' : (progress * 100).round()}%',
                  label: 'Today',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();
    final List<Habit> sorted = List<Habit>.of(habits)
      ..sort(
        (Habit a, Habit b) =>
            b.currentStreak(now).compareTo(a.currentStreak(now)),
      );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < sorted.length; index += 1) ...<Widget>[
            ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.surfaceContainerHighest,
                child: Text(
                  sorted[index].emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              title: Text(
                sorted[index].name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${sorted[index].completedDays.length} check-ins',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              trailing: Text(
                '${sorted[index].currentStreak(now)} day'
                '${sorted[index].currentStreak(now) == 1 ? '' : 's'}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (index != sorted.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: scheme.outlineVariant,
              ),
          ],
        ],
      ),
    );
  }
}
