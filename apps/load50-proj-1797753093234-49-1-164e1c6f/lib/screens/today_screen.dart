import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = store.today;
        final total = store.habits.length;
        final done = store.completedCount(today);
        final progress = store.progressFor(today);

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Today'),
              actions: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: IconButton.filledTonal(
                    tooltip: 'Add habit',
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      fullDate(today),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DailyProgressCard(
                    done: done,
                    total: total,
                    progress: progress,
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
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
                        if (total > 0)
                          Text(
                            '$done of $total',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_outlined,
                      title: 'Start a daily rhythm',
                      message:
                          'Pick one small habit and check it off each day. Your progress builds here.',
                      actionLabel: 'Add your first habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    for (final habit in store.habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HabitTile(
                          habit: habit,
                          done: habit.isDone(today),
                          streak: store.streakFor(habit),
                          onToggle: () {
                            HapticFeedback.selectionClick();
                            store.toggle(habit, today);
                          },
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: store.allDoneToday
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              final changed = store.completeAll(today);
                              if (changed > 0 && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      changed == 1
                                          ? '1 habit marked done'
                                          : '$changed habits marked done',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: Icon(
                        store.allDoneToday
                            ? Icons.celebration_rounded
                            : Icons.done_all_rounded,
                      ),
                      label: Text(
                        store.allDoneToday
                            ? 'All habits done'
                            : 'Mark all done',
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.track_changes_rounded,
                  color: scheme.onPrimaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Daily progress',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor:
                  scheme.onPrimaryContainer.withValues(alpha: 0.14),
              color: scheme.primary,
              semanticsLabel: 'Daily progress',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'Add a habit to start your checklist.'
                : done == total
                    ? 'Every habit checked off. Nice work!'
                    : '$done of $total habits complete today.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
