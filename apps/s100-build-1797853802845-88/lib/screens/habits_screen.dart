import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../util/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) async {
    final HabitDraft? draft = await showHabitEditor(context);
    if (draft == null) {
      return;
    }
    store.addHabit(draft.name, draft.emoji);
    HapticFeedback.lightImpact();
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final HabitDraft? draft = await showHabitEditor(context, habit: habit);
    if (draft == null) {
      return;
    }
    store.updateHabit(habit, draft.name, draft.emoji);
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.insertHabit(habit, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = dayOnly(DateTime.now());

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 76,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Habits'),
                const SizedBox(height: 2),
                Text(
                  '${habits.length} in your routine',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: habits.isEmpty
                ? EmptyState(
                    icon: Icons.playlist_add_check_rounded,
                    title: 'No habits yet',
                    message: 'Add something small you can repeat each day.',
                    action: FilledButton.icon(
                      onPressed: () => _addHabit(context),
                      icon: const Icon(Icons.add),
                      label: const Text('New habit'),
                    ),
                  )
                : Column(
                    children: <Widget>[
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          itemCount: habits.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int index) {
                            final Habit habit = habits[index];
                            final int streak = habit.currentStreak(today);
                            return Material(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(16),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    habit.emoji,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                title: Text(
                                  habit.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  streak == 0
                                      ? 'No streak yet'
                                      : '$streak day streak',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  tooltip: 'Habit options',
                                  onSelected: (String value) {
                                    if (value == 'edit') {
                                      _editHabit(context, habit);
                                    } else if (value == 'delete') {
                                      _deleteHabit(context, habit);
                                    }
                                  },
                                  itemBuilder: (BuildContext context) {
                                    return const <PopupMenuEntry<String>>[
                                      PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ];
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _addHabit(context),
                            icon: const Icon(Icons.add),
                            label: const Text('New habit'),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
