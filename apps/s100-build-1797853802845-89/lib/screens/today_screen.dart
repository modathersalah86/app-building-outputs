import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final habits = store.habits;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Today'),
            actions: <Widget>[
              IconButton(
                onPressed: onAddHabit,
                tooltip: 'New habit',
                icon: const Icon(Icons.add_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: habits.isEmpty
                ? _EmptyToday(onAddHabit: onAddHabit)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: <Widget>[
                      Text(
                        formatLongDate(store.today),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _TodaySummary(store: store),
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
                          Text(
                            '${store.completedToday}/${store.totalHabits}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final habit in habits) ...<Widget>[
                        HabitTile(
                          habit: habit,
                          completed: habit.isCompletedOn(store.today),
                          streak: habit.currentStreak(store.today),
                          onToggle: () {
                            HapticFeedback.selectionClick();
                            store.toggleHabit(habit.id);
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (store.todayProgress * 100).round();

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: CircularProgressIndicator(
                      value: store.todayProgress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      color: scheme.onPrimaryContainer,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.16),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    store.allDoneToday
                        ? 'All done for today'
                        : '${store.completedToday} of ${store.totalHabits} habits done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    store.allDoneToday
                        ? 'Nice work. Your streak is safe.'
                        : 'One check at a time. You have got this.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          scheme.onPrimaryContainer.withValues(alpha: 0.82),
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

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 48,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Start a small habit',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add one habit you can finish in a minute. Small steps add up.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
