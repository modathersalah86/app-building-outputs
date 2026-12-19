import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _openAddSheet(BuildContext context) {
    showAddHabitSheet(context, store);
  }

  @override
  Widget build(BuildContext context) {
    final List<Habit> habits = store.habits;
    final bool hasHabits = habits.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: <Widget>[
          if (hasHabits)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () => _openAddSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
        ],
      ),
      body: hasHabits
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: <Widget>[
                _TodaySummary(store: store),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Your habits',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${store.completedToday}/${habits.length}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final Habit habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HabitTile(habit: habit, store: store),
                  ),
              ],
            )
          : EmptyState(
              emoji: '🌱',
              title: 'Start your first habit',
              message:
                  'Pick one small thing to do today. A daily check mark is all it takes to begin.',
              action: FilledButton.icon(
                onPressed: () => _openAddSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a habit'),
              ),
            ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = store.habits.length;
    final int done = store.completedToday;
    final int remaining = total - done;
    final int percent = (store.todayProgress * 100).round();
    final String message;
    if (done == total) {
      message = 'Everything is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'A fresh start. Check off your first habit when it is done.';
    } else {
      message = remaining == 1
          ? 'One habit left for today.'
          : '$remaining habits left for today.';
    }

    return Card(
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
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
                        'TODAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        longDate(store.today),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '$done of $total complete',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: store.todayProgress,
                minHeight: 12,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: scheme.tertiary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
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
