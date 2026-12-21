import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAdd,
  });

  final HabitStore store;
  final VoidCallback onAdd;

  void _toggle(BuildContext context, Habit habit) {
    final today = store.today;
    final wasDone = habit.isDone(today);
    HapticFeedback.selectionClick();
    store.toggle(habit);
    if (!wasDone && store.allDoneToday) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('All habits checked off. Nice work.'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;
    final completed = store.completedToday;
    final total = habits.length;
    final allDone = store.allDoneToday;

    return ListView(
      key: const PageStorageKey<String>('today-list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        Text(
          store.dateLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        DailyProgressCard(
          completed: completed,
          total: total,
          allDone: allDone,
        ),
        const SizedBox(height: 24),
        if (total == 0)
          EmptyState(
            emoji: '🌱',
            title: 'Start your daily checklist',
            message:
                'Add one small habit you can repeat every day. It will show up here each morning.',
            actionLabel: 'Add your first habit',
            onAction: onAdd,
          )
        else ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "Today's checklist",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$completed of $total done',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final habit in habits)
            HabitTile(
              key: ValueKey<String>(habit.id),
              habit: habit,
              done: habit.isDone(today),
              streak: habit.streakEndingOn(today),
              onToggle: () => _toggle(context, habit),
            ),
          if (allDone) ...<Widget>[
            const SizedBox(height: 6),
            const _AllDoneBanner(),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
        ],
      ],
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.success,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.check_circle_rounded, color: appColors.onSuccess),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Every habit is checked off for today. Well done.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: appColors.onSuccess,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
