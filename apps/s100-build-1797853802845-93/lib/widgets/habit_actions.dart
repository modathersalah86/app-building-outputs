import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'habit_form_sheet.dart';

Future<void> addHabitFlow(BuildContext context, HabitStore store) async {
  final HabitDraft? draft = await showHabitSheet(context);
  if (draft == null || !context.mounted) {
    return;
  }
  store.addHabit(
    name: draft.name,
    emoji: draft.emoji,
    colorIndex: draft.colorIndex,
  );
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${draft.name} added to your checklist.')),
  );
}

Future<void> editHabitFlow(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  final HabitDraft? draft = await showHabitSheet(context, habit: habit);
  if (draft == null || !context.mounted) {
    return;
  }
  store.updateHabit(
    habit,
    name: draft.name,
    emoji: draft.emoji,
    colorIndex: draft.colorIndex,
  );
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Habit updated.')),
  );
}

Future<void> deleteHabitFlow(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: const Text('Delete habit?'),
      content: Text(
        '${habit.name} will be removed from your checklist. '
        'This cannot be undone.',
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  store.deleteHabit(habit);
  HapticFeedback.mediumImpact();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${habit.name} deleted.')),
  );
}

void toggleHabitToday(HabitStore store, Habit habit) {
  HapticFeedback.selectionClick();
  store.toggleToday(habit);
}

void completeAllToday(BuildContext context, HabitStore store) {
  if (store.allDoneToday || store.isEmpty) {
    return;
  }
  HapticFeedback.mediumImpact();
  store.markAllDone();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Every habit checked off. Nicely done.')),
  );
}
