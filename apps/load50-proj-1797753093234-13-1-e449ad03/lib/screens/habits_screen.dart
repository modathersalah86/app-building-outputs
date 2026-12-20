import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int index = store.indexOf(habit);
    HapticFeedback.mediumImpact();
    store.remove(habit);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.insertAt(index, habit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Habits',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              habits.isEmpty
                  ? 'Build your daily routine'
                  : '${habits.length} habits in your routine',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          if (habits.isEmpty)
            EmptyState(
              icon: Icons.spa_outlined,
              title: 'Start a new routine',
              message:
                  'Every habit begins with one check. Add something you want to do daily.',
              actionLabel: 'Create a habit',
              onAction: () => showHabitEditor(context, store),
            )
          else ...<Widget>[
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitRow(
                  habit: habit,
                  streak: store.currentStreak(habit),
                  totalCheckIns: habit.completedDates.length,
                  doneToday: store.isDone(habit, store.today),
                  onEdit: () => showHabitEditor(context, store, habit: habit),
                  onDelete: () => _deleteHabit(context, habit),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add),
              label: const Text('New habit'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.streak,
    required this.totalCheckIns,
    required this.doneToday,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int totalCheckIns;
  final bool doneToday;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color habitColor = Color(habit.colorValue);
    final Color tint = Color.alphaBlend(
      habitColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.4 : 0.2),
      scheme.surfaceContainerLow,
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            doneToday
                ? '$streak day streak · $totalCheckIns check-ins'
                : '$streak day streak · due today',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Habit options',
          icon: const Icon(Icons.more_vert),
          onSelected: (String value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'edit',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.edit_outlined),
                title: Text('Edit habit'),
              ),
            ),
            PopupMenuItem<String>(
              value: 'delete',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline),
                title: Text('Delete habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
