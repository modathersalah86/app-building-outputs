import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../util/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor.dart';
import '../widgets/progress_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) async {
    final HabitDraft? draft = await showHabitEditor(context);
    if (draft == null) {
      return;
    }
    store.addHabit(draft.name, draft.emoji);
    HapticFeedback.lightImpact();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${draft.name} added to your day.')),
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
        final int done = store.doneCount(today);

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 76,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Today'),
                const SizedBox(height: 2),
                Text(
                  friendlyDate(today),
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
                    icon: Icons.checklist_rounded,
                    title: 'A calmer day starts here',
                    message: 'Add a small habit and check it off each day.',
                    action: FilledButton.icon(
                      onPressed: () => _addHabit(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add your first habit'),
                    ),
                  )
                : Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: ProgressCard(done: done, total: habits.length),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: habits.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Habit habit = habits[index];
                            return HabitCheckTile(
                              habit: habit,
                              day: today,
                              onToggle: () {
                                store.toggle(habit, today);
                              },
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
                            label: const Text('Add habit'),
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
