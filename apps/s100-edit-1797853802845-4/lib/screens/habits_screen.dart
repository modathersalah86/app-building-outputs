import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final List<Habit> habits = store.habits;

          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: <Widget>[
                Text(
                  'Your daily routines',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Small actions, repeated often, add up to a calmer week.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  EmptyState(
                    icon: Icons.playlist_add_rounded,
                    title: 'Build your routine',
                    message:
                        'Add a habit you can check off each day. Keep it small and kind.',
                    actionLabel: 'Add your first habit',
                    onAction: onAddHabit,
                  ),
                ] else ...<Widget>[
                  const SizedBox(height: 4),
                  FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                  const SizedBox(height: 24),
                  for (int index = 0;
                      index < habits.length;
                      index += 1) ...<Widget>[
                    _HabitManageCard(
                      habit: habits[index],
                      onEdit: () => showHabitEditor(
                        context,
                        store,
                        habit: habits[index],
                      ),
                      onDelete: () => _confirmDelete(
                        context,
                        store,
                        habits[index],
                        index,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(DateTime.now());

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          habit.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$streak day${streak == 1 ? '' : 's'} in a row, '
          '${habit.completedDays.length} check-ins',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: PopupMenuButton<_HabitAction>(
          tooltip: 'Habit options',
          onSelected: (_HabitAction action) {
            switch (action) {
              case _HabitAction.edit:
                onEdit();
              case _HabitAction.delete:
                onDelete();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<_HabitAction>>[
            const PopupMenuItem<_HabitAction>(
              value: _HabitAction.edit,
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_outlined, size: 20),
                  SizedBox(width: 12),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem<_HabitAction>(
              value: _HabitAction.delete,
              child: Row(
                children: <Widget>[
                  Icon(Icons.delete_outline_rounded,
                      size: 20, color: scheme.error),
                  const SizedBox(width: 12),
                  Text('Delete', style: TextStyle(color: scheme.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _HabitAction { edit, delete }

Future<void> _confirmDelete(
  BuildContext context,
  HabitStore store,
  Habit habit,
  int index,
) async {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '“${habit.name}” and its check-in history will be removed.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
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

  if (confirmed != true || !context.mounted) {
    return;
  }

  store.removeHabit(habit.id);
  HapticFeedback.mediumImpact();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text('Habit deleted'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => store.restoreHabit(habit, index: index),
      ),
    ),
  );
}
