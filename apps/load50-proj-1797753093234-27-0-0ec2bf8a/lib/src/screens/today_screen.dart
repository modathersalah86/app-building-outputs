import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_cards.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Today'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Add habit',
                icon: const Icon(Icons.add_rounded),
                onPressed: () => showHabitFormSheet(context, store),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    shortDate(store.today),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (store.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A fresh start',
                    message:
                        'Add your first habit and check it off here each day.',
                    actionLabel: 'Create your first habit',
                    onAction: () => showHabitFormSheet(context, store),
                  )
                else ...<Widget>[
                  _TodaySummaryCard(store: store),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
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
                          '${store.doneToday} of ${store.habits.length}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final Habit habit in store.habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TodayHabitCard(
                        habit: habit,
                        done: habit.isDoneOn(store.today),
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggleToday(habit);
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = store.habits.length;
    final bool allDone = store.allDoneToday;

    final String headline = allDone
        ? 'All done for today'
        : '${store.doneToday} of $total done';

    final String message;
    if (allDone) {
      message = 'Small steps, every day. Come back tomorrow.';
    } else if (store.doneToday == 0) {
      message = 'Check off your first habit to get moving.';
    } else {
      final int left = store.remainingToday;
      message = left == 1
          ? 'One habit left to finish the day strong.'
          : '$left habits left to finish the day strong.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProgressRing(value: store.todayProgress, label: 'today'),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      headline,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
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
          SizedBox(
            width: double.infinity,
            child: allDone
                ? FilledButton.icon(
                    onPressed: () => showHabitFormSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add another habit'),
                  )
                : FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      store.completeAllToday();
                    },
                    icon: const Icon(Icons.done_all_rounded),
                    label: const Text('Complete all'),
                  ),
          ),
        ],
      ),
    );
  }
}
