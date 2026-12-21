import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_header.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(BuildContext context, Habit habit, DateTime day) {
    final willBeDone = !habit.isDone(day);
    store.toggle(habit, day);
    if (willBeDone) {
      HapticFeedback.mediumImpact();
      if (store.allDone) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('All habits complete for today'),
              duration: Duration(seconds: 2),
            ),
          );
      }
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final total = store.habits.length;
    final done = store.doneCount(today);
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(today);

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Today'),
          actions: [
            IconButton(
              onPressed: () => showAddHabitSheet(context, store),
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add habit',
            ),
            const SizedBox(width: 8),
          ],
        ),
        if (total == 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Start with one habit',
                message:
                    'Pick something small you can do every day. Your checklist will appear here.',
                actionLabel: 'Add your first habit',
                onAction: () => showAddHabitSheet(context, store),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                ProgressHeader(
                  done: done,
                  total: total,
                  dateLabel: dateLabel,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$done / $total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final habit in store.habits) ...[
                  HabitTile(
                    habit: habit,
                    done: habit.isDone(today),
                    streak: habit.currentStreak(today),
                    onToggle: () => _toggle(context, habit, today),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a habit'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
