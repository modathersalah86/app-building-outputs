import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();
    final DateTime today = HabitStore.dateOnly(now);
    final List<Habit> habits = store.habits;
    final int total = habits.length;
    final int done = store.completedOn(today);
    final double progress = total == 0 ? 0 : done / total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Text(
          'Today',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          longDate(now),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _TodayProgressCard(done: done, total: total, progress: progress),
        const SizedBox(height: 24),
        if (habits.isEmpty)
          const EmptyStateCard(
            icon: Icons.playlist_add_check_rounded,
            title: 'Your day is a blank page',
            message:
                'Add a habit and it will show up here as a simple daily checklist.',
          )
        else ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily checklist',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$done of $total done',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final Habit habit in habits) ...<Widget>[
            HabitCheckTile(
              key: ValueKey<String>(habit.id),
              habit: habit,
              completed: store.isCompleted(habit.id, today),
              streak: store.streakFor(habit.id, now: now),
              onToggle: () {
                HapticFeedback.lightImpact();
                store.toggle(habit.id, today);
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => showHabitEditor(context, store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add habit'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color foreground = scheme.onPrimaryContainer;

    final String headline;
    if (total == 0) {
      headline = 'Start small';
    } else if (done == 0) {
      headline = 'A fresh start';
    } else if (done == total) {
      headline = 'All done for today';
    } else {
      headline = 'Keep the rhythm';
    }

    final String detail = total == 0
        ? 'Add a habit to begin your checklist.'
        : '$done of $total habits complete';
    final String footer = total == 0
        ? 'One small step is enough.'
        : done == total
            ? 'A perfect day. Enjoy the calm.'
            : 'One check at a time.';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            ProgressRing(
              value: progress,
              color: foreground,
              trackColor: foreground.withValues(alpha: 0.16),
              center: Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    headline,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.88),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Icon(
                        done == total && total > 0
                            ? Icons.celebration_rounded
                            : Icons.local_fire_department_rounded,
                        size: 18,
                        color: foreground,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          footer,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ],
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
