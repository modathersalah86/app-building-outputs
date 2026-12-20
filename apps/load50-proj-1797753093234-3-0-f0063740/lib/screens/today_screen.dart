import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/app_progress.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final scheduled = store.habitsForDay(today);
    final progress = store.dayProgress(today);
    final remaining = progress.total - progress.done;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                onPressed: () => showHabitFormSheet(context, store),
                tooltip: 'New habit',
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'LOAD 3-0',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatFullDate(today),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              if (store.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your checklist starts here',
                  message:
                      'Add a small habit you can repeat each day. It only takes a minute to set up.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitFormSheet(context, store),
                )
              else if (scheduled.isEmpty)
                EmptyState(
                  icon: Icons.self_improvement_rounded,
                  title: 'A lighter day',
                  message:
                      'No habits are scheduled for today. Enjoy the pause, or add one for today.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitFormSheet(context, store),
                )
              else ...<Widget>[
                _DailyProgressCard(done: progress.done, total: progress.total),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InfoPill(
                      icon: Icons.task_alt_rounded,
                      label: '${progress.done} of ${progress.total}',
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var index = 0;
                    index < scheduled.length;
                    index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 10),
                  TodayHabitTile(
                    habit: scheduled[index],
                    completed: scheduled[index].isCompletedOn(today),
                    streak: scheduled[index].currentStreak(today),
                    onTap: () => _toggleHabit(scheduled[index]),
                  ),
                ],
                const SizedBox(height: 20),
                if (remaining > 0)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _completeAll(context, today),
                      icon: const Icon(Icons.done_all_rounded),
                      label: const Text('Mark all done'),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitFormSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _toggleHabit(Habit habit) {
    final completed = store.toggleCompletion(habit.id, store.today);
    if (completed) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _completeAll(BuildContext context, DateTime today) {
    final messenger = ScaffoldMessenger.of(context);
    final touched = store.completeAll(today);
    if (touched.isEmpty) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          touched.length == 1
              ? '1 habit marked done'
              : '${touched.length} habits marked done',
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.uncompleteHabits(touched, today);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final ratio = total == 0 ? 0.0 : done / total;
    final percent = (ratio * 100).round();
    final allDone = total > 0 && done == total;

    final Color containerColor;
    final Color onContainer;
    final Color accent;
    if (allDone) {
      containerColor = semantic.successContainer;
      onContainer = semantic.onSuccessContainer;
      accent = semantic.success;
    } else {
      containerColor = scheme.primaryContainer;
      onContainer = scheme.onPrimaryContainer;
      accent = scheme.primary;
    }

    final String message;
    if (allDone) {
      message = 'Every habit checked off. Enjoy the win.';
    } else if (done == 0) {
      message = 'A fresh start. Pick one small win.';
    } else if (done * 2 == total) {
      message = 'Halfway there. One habit at a time.';
    } else if (done * 2 < total) {
      message = 'Nice start. Keep the momentum going.';
    } else {
      message = 'Almost there. Finish strong.';
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -38,
            top: -52,
            child: _DecorativeCircle(
              size: 150,
              color: onContainer.withValues(alpha: 0.06),
            ),
          ),
          Positioned(
            right: 72,
            bottom: -56,
            child: _DecorativeCircle(
              size: 112,
              color: onContainer.withValues(alpha: 0.05),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            allDone ? 'DAILY RHYTHM' : 'DAILY PROGRESS',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: onContainer,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            allDone
                                ? 'All done for today'
                                : '$done of $total done',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: onContainer,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            message,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: onContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    ProgressRing(
                      value: ratio,
                      color: accent,
                      trackColor: onContainer.withValues(alpha: 0.16),
                      size: 88,
                      strokeWidth: 9,
                      semanticsLabel: 'Daily progress',
                      child: SizedBox(
                        width: 54,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$percent%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: onContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ProgressBar(
                  value: ratio,
                  color: accent,
                  backgroundColor: onContainer.withValues(alpha: 0.16),
                  height: 10,
                  semanticsLabel: 'Daily checklist progress',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
