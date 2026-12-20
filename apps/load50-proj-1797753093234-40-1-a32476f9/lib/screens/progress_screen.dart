import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../utils/habit_flows.dart';
import '../widgets/empty_state.dart';
import '../widgets/streak_card.dart';
import '../widgets/weekly_bar_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.onGoToToday});

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final store = HabitScope.of(context);
    final today = dateOnly(DateTime.now());
    final habits = store.habits;
    final days = [
      for (var i = 6; i >= 0; i -= 1) daysBefore(today, i),
    ];
    final rates = store.weeklyRates(today);
    final checkIns = days.fold<int>(
      0,
      (sum, day) => sum + store.completedCountOn(day),
    );
    final possible = store.habitCount * 7;
    final weeklyRate = possible == 0 ? 0.0 : checkIns / possible;
    final weeklyPercent = (weeklyRate * 100).round();

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'The last seven days',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  emoji: '📊',
                  title: 'Nothing to chart yet',
                  message:
                      'Add a habit and check it off on Today to watch your weekly progress grow here.',
                  actionLabel: 'Add your first habit',
                  onAction: () => addHabitFlow(context),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$weeklyPercent%',
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'of check-ins completed this week',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'You checked in $checkIns of $possible times.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        WeeklyBarChart(days: days, rates: rates),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Your streaks',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  store.bestStreak(today) == 1
                      ? 'Best current run: 1 day'
                      : 'Best current run: ${store.bestStreak(today)} days',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StreakCard(habit: habit, days: days),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onGoToToday,
                    icon: const Icon(Icons.today_rounded),
                    label: const Text('View today\'s checklist'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
