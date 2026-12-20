import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../utils/habit_flows.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  void _toggle(HabitStore store, Habit habit, DateTime today) {
    HapticFeedback.selectionClick();
    store.toggle(today, habit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final store = HabitScope.of(context);
    final today = dateOnly(DateTime.now());
    final habits = store.habits;
    final total = habits.length;
    final completed = store.completedCountOn(today);
    final bestStreak = store.bestStreak(today);

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Today'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                tooltip: 'Add habit',
                onPressed: () => addHabitFlow(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                longDate(today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodaySummaryCard(
                completed: completed,
                total: total,
                bestStreak: bestStreak,
              ),
              const SizedBox(height: 28),
              if (habits.isEmpty)
                EmptyState(
                  emoji: '🌱',
                  title: 'No habits yet',
                  message:
                      'Add the first habit you want to practice, then check it off here each day.',
                  actionLabel: 'Add your first habit',
                  onAction: () => addHabitFlow(context),
                )
              else ...[
                Text(
                  'Daily checklist',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  completed == total
                      ? 'Every habit checked off today'
                      : '$completed of $total done today',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(
                      habit: habit,
                      today: today,
                      onToggle: () => _toggle(store, habit, today),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => addHabitFlow(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.completed,
    required this.total,
    required this.bestStreak,
  });

  final int completed;
  final int total;
  final int bestStreak;

  String get _message {
    if (total == 0) {
      return 'Add a habit to start your checklist.';
    }
    if (completed == total) {
      return 'All done. Enjoy the rest of your day.';
    }
    if (completed == 0) {
      return 'A fresh start. Check off your first habit.';
    }
    final remaining = total - completed;
    return remaining == 1
        ? 'One habit left to finish today\'s list.'
        : '$remaining habits left to finish today\'s list.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : completed / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ProgressRing(
              value: progress,
              size: 108,
              strokeWidth: 10,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$completed/$total',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        'done',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today\'s progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SummaryChip(
                        icon: Icons.local_fire_department_rounded,
                        label: bestStreak == 1
                            ? '1 day best streak'
                            : '$bestStreak day best streak',
                      ),
                      _SummaryChip(
                        icon: Icons.checklist_rounded,
                        label: total == 1 ? '1 habit' : '$total habits',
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

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
