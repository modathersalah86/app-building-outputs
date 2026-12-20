import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_cards.dart';
import '../widgets/habit_form_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check-in history.',
          ),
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
    if (confirmed != true) return;
    HapticFeedback.mediumImpact();
    store.removeHabit(habit);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return Scaffold(
          appBar: AppBar(title: const Text('Habits')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    habits.isEmpty
                        ? 'Your routine lives here.'
                        : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your routine. Tap one to edit it.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.playlist_add_check_circle_outlined,
                    title: 'No habits yet',
                    message:
                        'Add something you want to repeat each day. You can change it anytime.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitFormSheet(context, store),
                  )
                else ...<Widget>[
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitManageCard(
                        habit: habit,
                        onEdit: () =>
                            showHabitFormSheet(context, store, habit: habit),
                        onDelete: () => _confirmDelete(context, store, habit),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitFormSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
