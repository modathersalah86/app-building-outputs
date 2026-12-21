import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/emoji_avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_actions.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        return Scaffold(
          appBar: AppBar(title: const Text('Habits')),
          body: habits.isEmpty
              ? EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits yet',
                  message:
                      'Create your first habit and it will show up on today\'s checklist.',
                  actionLabel: 'New habit',
                  onAction: () => addHabitFlow(context, store),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Everything you track, in one place. Tap a habit to edit it.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int index = 0; index < habits.length; index += 1) ...<Widget>[
                      _HabitCard(
                        habit: habits[index],
                        streak: habits[index].streak(today),
                        weekly: habits[index].completedInLast(today, 7),
                        onEdit: () => editHabitFlow(context, store, habits[index]),
                        onDelete: () =>
                            deleteHabitFlow(context, store, habits[index]),
                      ),
                      if (index != habits.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
          bottomNavigationBar: habits.isEmpty
              ? null
              : SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: FilledButton.icon(
                    onPressed: () => addHabitFlow(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.weekly,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weekly;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String streakLabel =
        streak > 0 ? '$streak-day streak' : 'No active streak';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        leading: EmojiAvatar(
          emoji: habit.emoji,
          colorIndex: habit.colorIndex,
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '$weekly of 7 days checked · $streakLabel',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: PopupMenuButton<_HabitAction>(
          tooltip: 'Habit options',
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (_HabitAction action) {
            switch (action) {
              case _HabitAction.edit:
                onEdit();
                break;
              case _HabitAction.delete:
                onDelete();
                break;
            }
          },
          itemBuilder: (BuildContext context) =>
              <PopupMenuEntry<_HabitAction>>[
            const PopupMenuItem<_HabitAction>(
              value: _HabitAction.edit,
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 12),
                  Text('Edit habit'),
                ],
              ),
            ),
            PopupMenuItem<_HabitAction>(
              value: _HabitAction.delete,
              child: Row(
                children: <Widget>[
                  Icon(Icons.delete_outline_rounded, color: scheme.error),
                  const SizedBox(width: 12),
                  Text('Delete habit', style: TextStyle(color: scheme.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
