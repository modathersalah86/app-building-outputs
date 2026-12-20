import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = store.today;
    final List<Habit> habits = store.habits;
    final int done = store.doneCount(today);
    final int total = habits.length;
    final bool allDone = total > 0 && done == total;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Today',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              MaterialLocalizations.of(context).formatFullDate(today),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          _ProgressCard(done: done, total: total, allDone: allDone),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily checklist',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (total > 0)
                Text(
                  '$done of $total',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (habits.isEmpty)
            EmptyState(
              icon: Icons.checklist_rtl,
              title: 'No habits yet',
              message:
                  'Add your first habit and start checking it off each day.',
              actionLabel: 'Add your first habit',
              onAction: () => showHabitEditor(context, store),
            )
          else ...<Widget>[
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HabitCheckTile(
                  habit: habit,
                  done: store.isDone(habit, today),
                  streak: store.currentStreak(habit),
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    store.toggle(habit, today);
                  },
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add),
              label: const Text('New habit'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.allDone,
  });

  final int done;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double progress = total == 0 ? 0 : done / total;
    final int percent = (progress * 100).round();
    final Color accent = allDone ? successColor(scheme) : scheme.primary;
    final String summary;
    if (total == 0) {
      summary = 'Add a habit to begin.';
    } else if (allDone) {
      summary = 'All $total habits complete. Keep it going tomorrow.';
    } else {
      summary = '$done of $total habits complete';
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  allDone ? Icons.emoji_events_outlined : Icons.bolt_outlined,
                  color: accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    allDone ? 'All done for today' : "Today's progress",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$percent%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
