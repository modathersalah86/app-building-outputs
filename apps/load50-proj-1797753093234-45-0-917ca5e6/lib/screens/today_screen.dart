import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  Future<void> _addHabit(BuildContext context) async {
    final draft = await showHabitEditor(context, store: store);
    if (draft == null || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.addHabit(draft);
  }

  void _toggleHabit(Habit habit) {
    final wasAllDone = store.allDone;
    store.toggleToday(habit.id);
    if (!wasAllDone && store.allDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  String _greeting(int hour) {
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = store.activeHabits;
    final today = store.today;
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(today);
    final hasPaused = store.pausedCount > 0;

    final List<Widget> content = <Widget>[
      Text(
        'LOAD 45-0',
        style: textTheme.labelSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        _greeting(store.now.hour),
        style: textTheme.headlineSmall?.copyWith(color: scheme.onSurface),
      ),
      const SizedBox(height: 2),
      Text(
        dateLabel,
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
    ];

    if (active.isEmpty) {
      content.add(
        EmptyState(
          icon:
              hasPaused ? Icons.pause_circle_outline : Icons.checklist_rounded,
          title: hasPaused ? 'Nothing on today\'s list' : 'A fresh page',
          message: hasPaused
              ? 'Your habits are paused. Resume one or create a new routine to see it here.'
              : 'Start with one small routine you can repeat every day.',
          actionLabel: hasPaused ? 'Manage habits' : 'Add a habit',
          actionIcon: hasPaused ? Icons.tune_rounded : Icons.add_rounded,
          onAction: hasPaused ? onOpenHabits : () => _addHabit(context),
        ),
      );
    } else {
      content.add(_TodayHero(store: store));
      content.add(const SizedBox(height: 24));

      for (final part in DayPart.values) {
        final habits = store.activeHabitsFor(part);
        if (habits.isEmpty) {
          continue;
        }
        final done = habits.where((habit) => habit.isCompletedOn(today)).length;
        content
            .add(_DayPartHeader(part: part, done: done, total: habits.length));
        content.add(const SizedBox(height: 8));
        for (final habit in habits) {
          content.add(
            HabitCheckTile(
              habit: habit,
              completed: habit.isCompletedOn(today),
              streak: habit.currentStreak(today),
              onToggle: () => _toggleHabit(habit),
            ),
          );
          content.add(const SizedBox(height: 8));
        }
        content.add(const SizedBox(height: 12));
      }

      content.add(const SizedBox(height: 4));
      content.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _addHabit(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(children: content),
        ),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final total = store.activeCount;
    final done = store.completedTodayCount;
    final progress = store.todayProgress;
    final allDone = store.allDone;
    final background =
        allDone ? colors.successContainer : scheme.primaryContainer;
    final foreground =
        allDone ? colors.onSuccessContainer : scheme.onPrimaryContainer;
    final ringColor = allDone ? colors.success : scheme.primary;
    final percent = (progress * 100).round();
    final remaining = total - done;

    final String title;
    final String message;
    if (allDone) {
      title = 'All done for today';
      message = 'Every habit is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      title = 'Ready when you are';
      message = 'Check off your first habit to get the day moving.';
    } else {
      title = 'Keep your momentum';
      message =
          '$remaining ${remaining == 1 ? 'habit' : 'habits'} to go. One small step at a time.';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(
            value: progress,
            size: 84,
            strokeWidth: 9,
            color: ringColor,
            trackColor: foreground.withValues(alpha: 0.14),
            textColor: foreground,
            semanticLabel: 'Today\'s progress',
            semanticValue: '$done of $total habits complete, $percent percent',
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      allDone ? Icons.celebration_rounded : Icons.bolt_rounded,
                      size: 18,
                      color: foreground,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        allDone ? 'Day complete' : 'Today\'s progress',
                        style: textTheme.labelLarge?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: foreground.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$done of $total done',
                    style: textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPartHeader extends StatelessWidget {
  const _DayPartHeader({
    required this.part,
    required this.done,
    required this.total,
  });

  final DayPart part;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      header: true,
      child: Row(
        children: <Widget>[
          Icon(part.icon, size: 20, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              part.label,
              style: textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$done of $total',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
