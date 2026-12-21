import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/week_strip.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final selected = store.selectedDate;
        final habits = store.habits;
        final done = store.completedCountFor(selected);
        final total = habits.length;
        final ratio = total == 0 ? 0.0 : done / total;
        final isToday = store.isTodaySelected;

        return CustomScrollView(
          key: const Key('today-screen'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: Text(isToday ? 'Today' : 'Checklist'),
              actions: [
                if (!isToday)
                  IconButton(
                    tooltip: 'Back to today',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      store.selectToday();
                    },
                    icon: const Icon(Icons.today_rounded),
                  ),
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: () => showHabitEditorSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'STRESS 68',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    longDate(selected),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isToday
                        ? 'Your calm checklist for today.'
                        : 'Reviewing your checklist from this day.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _DailyProgressCard(
                    done: done,
                    total: total,
                    ratio: ratio,
                    isToday: isToday,
                  ),
                  const SizedBox(height: 24),
                  WeekStrip(store: store),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          total == 0 ? 'No habits yet' : '$done of $total done',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (habits.isEmpty)
                    EmptyStateCard(
                      icon: Icons.checklist_rounded,
                      title: 'Your checklist is clear',
                      message:
                          'Add the first habit you want to repeat each day.',
                      actionLabel: 'Add your first habit',
                      onAction: () => showHabitEditorSheet(context, store),
                    )
                  else ...[
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitCheckTile(
                          habit: habit,
                          done: store.isCompleted(habit.id, selected),
                          streak: store.streakFor(habit),
                          isToday: isToday,
                          onToggle: () => store.toggleHabit(
                            habit.id,
                            onDate: selected,
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    FilledButton.icon(
                      onPressed: () => showHabitEditorSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
                    ),
                  ],
                ],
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
    required this.ratio,
    required this.isToday,
  });

  final int done;
  final int total;
  final double ratio;
  final bool isToday;

  String get _message {
    if (total == 0) {
      return 'Add a habit to start your checklist.';
    }
    if (done == total) {
      return 'Everything is checked off. Enjoy the calm.';
    }
    if (done == 0) {
      return 'Pick one small habit to begin.';
    }
    final left = total - done;
    return '$left ${left == 1 ? 'habit' : 'habits'} left. Keep going at your pace.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final complete = total > 0 && done == total;
    final heading = isToday ? 'Daily progress' : 'Progress for this day';

    return Semantics(
      container: true,
      label: '$heading. $done of $total habits complete. $_message',
      child: ExcludeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: complete
                                  ? palette.successContainer
                                  : scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              complete
                                  ? Icons.check_rounded
                                  : Icons.today_rounded,
                              size: 18,
                              color: complete
                                  ? palette.onSuccessContainer
                                  : scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              heading,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        total == 0 ? '0 of 0 complete' : '$done of $total complete',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: ratio),
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return CircularProgressIndicator(
                              value: value,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              backgroundColor: scheme.surfaceContainerHighest,
                              color: complete ? palette.success : scheme.primary,
                            );
                          },
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${(ratio * 100).round()}%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            total == 0 ? 'ready' : 'complete',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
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
        ),
      ),
    );
  }
}
