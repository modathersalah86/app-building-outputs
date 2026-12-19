import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(Habit habit, DateTime today) {
    final willComplete = !habit.isCompletedOn(today);
    HapticFeedback.lightImpact();
    store.toggleHabit(habit.id, today);
    if (willComplete && store.allDone(today)) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final habits = store.habits;
    final total = habits.length;
    final done = store.completedCount(today);
    final remaining = total - done;
    final allDone = store.allDone(today);

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(pinned: true, title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      longDate(today),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (total == 0)
                EmptyState(
                  emoji: '🌱',
                  title: 'A fresh start',
                  message:
                      'Add your first habit and build a gentle daily checklist.',
                  actionLabel: 'Add your first habit',
                  onAction: () => openAddHabitSheet(context, store),
                )
              else ...<Widget>[
                _ProgressCard(
                  done: done,
                  total: total,
                  remaining: remaining,
                  allDone: allDone,
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$done of $total done',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitCheckTile(
                      key: ValueKey<String>('today-${habit.id}'),
                      habit: habit,
                      completed: habit.isCompletedOn(today),
                      today: today,
                      onToggle: () => _toggleHabit(habit, today),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => openAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add another habit'),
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.remaining,
    required this.allDone,
  });

  final int done;
  final int total;
  final int remaining;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;
    final foreground = scheme.onPrimaryContainer;

    final String message;
    if (allDone) {
      message = 'All done for today. Enjoy the calm.';
    } else if (remaining == 1) {
      message = 'One small step left for today.';
    } else {
      message = '$remaining small steps left for today.';
    }

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Semantics(
              label: 'Daily progress: $done of $total habits complete',
              child: SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor:
                            foreground.withValues(alpha: 0.16),
                        color: scheme.primary,
                      ),
                    ),
                    ExcludeSemantics(
                      child: Text(
                        '$done/$total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    allDone ? 'Today is complete' : "Today's progress",
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
