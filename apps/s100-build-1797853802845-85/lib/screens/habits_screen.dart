import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _delete(BuildContext context, Habit habit) {
    HapticFeedback.mediumImpact();
    final index = store.removeHabit(habit);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverList.list(
                  children: [
                    Text(
                      store.isEmpty
                          ? 'Habits you want to repeat every day will live here.'
                          : 'Tap a habit to check it off for today. Use the menu to remove one.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (store.isEmpty)
                      EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'No habits yet',
                        message: 'Start with one tiny action you can repeat daily.',
                        actionLabel: 'Create a habit',
                        onAction: () => showAddHabitSheet(context, store),
                      )
                    else ...[
                      for (final habit in store.habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitCard(
                            habit: habit,
                            store: store,
                            showCheck: false,
                            trailing: PopupMenuButton<String>(
                              tooltip: 'Options for ${habit.name}',
                              icon: const Icon(Icons.more_vert_rounded),
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _delete(context, habit);
                                }
                              },
                              itemBuilder: (menuContext) => const [
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded),
                                      SizedBox(width: 12),
                                      Text('Delete habit'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => showAddHabitSheet(context, store),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
