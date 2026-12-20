import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../widgets/habit_editor_sheet.dart';

Future<void> addHabitFlow(BuildContext context) async {
  final store = HabitScope.of(context);
  final draft = await showHabitSheet(context);
  if (draft == null) {
    return;
  }
  HapticFeedback.mediumImpact();
  store.addHabit(name: draft.name, emoji: draft.emoji, color: draft.color);
}

Future<void> editHabitFlow(BuildContext context, Habit habit) async {
  final store = HabitScope.of(context);
  final draft = await showHabitSheet(context, habit: habit);
  if (draft == null) {
    return;
  }
  HapticFeedback.selectionClick();
  store.updateHabit(
    habit.id,
    name: draft.name,
    emoji: draft.emoji,
    color: draft.color,
  );
}

Future<void> deleteHabitFlow(BuildContext context, Habit habit) async {
  final store = HabitScope.of(context);
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '${habit.name} and its check-in history will be removed. This cannot be undone.',
        ),
        actions: [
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
  if (confirmed != true) {
    return;
  }
  HapticFeedback.mediumImpact();
  store.deleteHabit(habit.id);
}
