import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final List<Habit> habits = store.habits;
    final bool allDone = store.allDoneToday;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            IconButton(
              onPressed: onAddHabit,
              tooltip: 'Add habit',
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                formatLongDate(store.today),
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              ProgressCard(
                completed: store.completedToday,
                total: habits.length,
              ),
              const SizedBox(height: 24),
              if (habits.isEmpty)
                EmptyState(
                  emoji: '🌤️',
                  title: 'Your checklist is empty',
                  message:
                      'Add one small habit and start a gentle daily routine.',
                  actionLabel: 'Add your first habit',
                  onAction: onAddHabit,
                )
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!allDone)
                      TextButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          store.markAllDoneToday();
                        },
                        child: const Text('Mark all done'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final Habit habit in habits)
                  HabitChecklistTile(
                    habit: habit,
                    done: habit.isDoneOn(store.today),
                    streak: habit.streakFor(store.today),
                    onToggle: () {
                      HapticFeedback.mediumImpact();
                      store.toggleToday(habit.id);
                    },
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}
