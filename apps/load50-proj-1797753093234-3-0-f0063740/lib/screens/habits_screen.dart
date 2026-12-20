import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final positions = <String, int>{
      for (var i = 0; i < store.habits.length; i++) store.habits[i].id: i,
    };
    final habits = List<Habit>.of(store.habits)
      ..sort((a, b) {
        final byTime = a.timeOfDay.order.compareTo(b.timeOfDay.order);
        if (byTime != 0) {
          return byTime;
        }
        return (positions[a.id] ?? 0).compareTo(positions[b.id] ?? 0);
      });

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(
            children: <Widget>[
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message:
                      'Add a small routine you can repeat each day. You can always edit it later.',
                  actionLabel: 'New habit',
                  onAction: () => showHabitFormSheet(context, store),
                )
              else ...<Widget>[
                Text(
                  'Small routines, repeated often. Shape the habits that fit your day.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitFormSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Your habits',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InfoPill(
                      icon: Icons.list_alt_rounded,
                      label: '${habits.length} total',
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < habits.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 12),
                  HabitListCard(
                    habit: habits[index],
                    today: today,
                    onTap: () => showHabitFormSheet(
                      context,
                      store,
                      habit: habits[index],
                    ),
                    onEdit: () => showHabitFormSheet(
                      context,
                      store,
                      habit: habits[index],
                    ),
                    onDelete: () => _confirmDelete(context, habits[index]),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text('Its completion history will be removed too.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    final removed = store.deleteHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    if (!messenger.mounted) {
      return;
    }
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${habit.name}" deleted'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.restoreHabit(removed.habit, removed.index);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }
}
