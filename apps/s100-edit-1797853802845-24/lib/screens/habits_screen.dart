import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_icon_badge.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final DateTime now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Text(
          'My habits',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          habits.isEmpty
              ? 'A quiet list for now.'
              : '${habits.length} habit${habits.length == 1 ? '' : 's'} to keep you steady.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        if (habits.isEmpty)
          const EmptyStateCard(
            icon: Icons.eco_rounded,
            title: 'No habits yet',
            message:
                'Add your first habit and keep the checklist short and kind.',
          )
        else
          for (final Habit habit in habits) ...<Widget>[
            _HabitManageCard(habit: habit, store: store, now: now),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => showHabitEditor(context, store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add habit'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.store,
    required this.now,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = store.streakFor(habit.id, now: now);
    final int weekCount = store.completionsForHabitInLastDays(
      habit.id,
      7,
      now: now,
    );
    final String streakText = streak == 0
        ? 'No streak yet'
        : '$streak day${streak == 1 ? '' : 's'} in a row';
    final String weekText = '$weekCount of 7 days this week';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        child: Row(
          children: <Widget>[
            HabitIconBadge(habit: habit),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$streakText, $weekText',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Habit options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (String value) async {
                if (value == 'edit') {
                  await showHabitEditor(context, store, habit: habit);
                } else if (value == 'delete') {
                  await _confirmDelete(context, store, habit);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit habit'),
                ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Delete habit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.deleteHabit(habit.id);
      HapticFeedback.mediumImpact();
    }
  }
}
