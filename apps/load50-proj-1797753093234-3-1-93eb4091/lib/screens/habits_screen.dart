import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_manage_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final Future<void> Function() onAddHabit;
  final Future<void> Function(Habit habit) onEditHabit;

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: scheme.error,
            size: 28,
          ),
          title: const Text('Delete this habit?'),
          content: Text(
            '"${habit.name}" and its check-off history will be removed. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;
    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Habit deleted.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.track_changes_rounded,
                  title: 'No habits yet',
                  message:
                      'Add one small habit and it will appear on your daily checklist.',
                  action: FilledButton.icon(
                    onPressed: () {
                      onAddHabit();
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                )
              else ...[
                _RoutineHeader(
                  count: habits.length,
                  onAddHabit: () {
                    onAddHabit();
                  },
                ),
                const SizedBox(height: 20),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitManageCard(
                      habit: habit,
                      store: store,
                      onEdit: () {
                        onEditHabit(habit);
                      },
                      onDelete: () {
                        _confirmDelete(context, store, habit);
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                const _TipCard(),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _RoutineHeader extends StatelessWidget {
  const _RoutineHeader({
    required this.count,
    required this.onAddHabit,
  });

  final int count;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your routine',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$count ${count == 1 ? 'habit' : 'habits'} in your daily rhythm.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onAddHabit,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New habit'),
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.tips_and_updates_outlined,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Small, specific habits are easier to keep. Tap a habit to edit it.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
