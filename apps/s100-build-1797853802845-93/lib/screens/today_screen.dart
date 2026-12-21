import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_actions.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  String _encouragement(double progress) {
    if (progress <= 0) {
      return 'A fresh start. Pick one habit to begin.';
    }
    if (progress < 0.5) {
      return 'Good start. Keep the momentum going.';
    }
    if (progress < 1) {
      return 'Almost there. Just a few more checks.';
    }
    return 'All done for today. Enjoy the rest of your day.';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Today'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Add habit',
                onPressed: () => addHabitFlow(context, store),
                icon: const Icon(Icons.add_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: store.isEmpty
              ? EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A calmer daily routine',
                  message:
                      'Add a habit and check it off each day. Small wins add up.',
                  actionLabel: 'Add your first habit',
                  onAction: () => addHabitFlow(context, store),
                )
              : _TodayContent(
                  store: store,
                  encouragement: _encouragement(store.todayProgress),
                  theme: theme,
                  scheme: scheme,
                ),
        );
      },
    );
  }
}

class _TodayContent extends StatelessWidget {
  const _TodayContent({
    required this.store,
    required this.encouragement,
    required this.theme,
    required this.scheme,
  });

  final HabitStore store;
  final String encouragement;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final DateTime today = store.today;
    final List<Habit> habits = store.habits;
    final bool allDone = store.allDoneToday;
    final Color success = AppColors.success(theme.brightness);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            prettyDate(today),
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: scheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ProgressRing(
                      value: store.todayProgress,
                      complete: allDone,
                      semanticsLabel:
                          '${(store.todayProgress * 100).round()} percent of today complete',
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${store.doneToday} of ${store.totalToday} complete',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            encouragement,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: store.todayProgress,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: allDone ? success : scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                if (allDone)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer(theme.brightness),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.check_circle_rounded, color: success),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Every habit is checked off for today.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => completeAllToday(context, store),
                      icon: const Icon(Icons.done_all_rounded),
                      label: const Text('Mark all done'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily checklist',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${store.doneToday}/${store.totalToday}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (int index = 0; index < habits.length; index += 1) ...<Widget>[
          HabitTile(
            habit: habits[index],
            done: habits[index].isDone(today),
            streak: habits[index].streak(today),
            onToggle: () => toggleHabitToday(store, habits[index]),
          ),
          if (index != habits.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
