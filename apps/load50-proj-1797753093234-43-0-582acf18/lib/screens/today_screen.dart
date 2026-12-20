import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final habits = store.habits;
    final done = store.completedCount(today);
    final total = habits.length;
    final ratio = total == 0 ? 0.0 : done / total;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                formatLongDate(today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodayProgressCard(done: done, total: total, ratio: ratio),
              const SizedBox(height: 24),
              if (total == 0)
                EmptyState(
                  icon: Icons.eco_outlined,
                  title: 'Start with one small habit',
                  message:
                      'A daily checklist works best when it is short and kind. Add your first habit to begin.',
                  actionLabel: 'Create a habit',
                  onAction: onAddHabit,
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$done of $total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: HabitCheckTile(
                      habit: habit,
                      done: habit.isDone(today),
                      streak: store.streakFor(habit),
                      onToggle: () {
                        HapticFeedback.lightImpact();
                        store.toggleToday(habit);
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onAddHabit,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ],
            ],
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
    required this.ratio,
  });

  final int done;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = total > 0 && done == total;
    final remaining = total - done;
    final percent = (ratio * 100).round();

    final String message;
    if (total == 0) {
      message = 'Add a habit to see your day take shape.';
    } else if (allDone) {
      message = 'All done for today. Lovely work.';
    } else if (remaining == 1) {
      message = 'One habit left. You are nearly there.';
    } else {
      message = '$remaining habits left. One at a time.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's progress",
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$done of $total complete',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _ProgressRing(
                percent: percent,
                ratio: ratio,
                allDone: allDone,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: allDone ? scheme.success : scheme.primary,
              semanticsLabel: 'Daily progress',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                allDone
                    ? Icons.check_circle_rounded
                    : Icons.tips_and_updates_outlined,
                size: 18,
                color: allDone ? scheme.success : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: allDone ? scheme.success : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.percent,
    required this.ratio,
    required this.allDone,
  });

  final int percent;
  final double ratio;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: ratio),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return SizedBox.expand(
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: allDone ? scheme.success : scheme.primary,
                  semanticsLabel: 'Progress',
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$percent%',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
