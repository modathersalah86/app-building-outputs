import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) async {
    await showHabitEditor(context, store);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit added to your daily checklist')),
    );
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    await showHabitEditor(context, store, habit: habit);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit updated')),
    );
  }

  Future<void> _deleteHabit(BuildContext context, Habit habit) async {
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed. '
            'This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    store.removeHabit(habit.id);
    await HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final habits = store.habits;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Habits')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  habits.isEmpty
                      ? 'Build a routine you can keep'
                      : '${habits.length} daily ${habits.length == 1 ? 'habit' : 'habits'} in your routine',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                if (habits.isEmpty)
                  _EmptyHabits(onAdd: () => _addHabit(context))
                else ...[
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ManageHabitCard(
                        habit: habit,
                        weeklyCount: habit.completionsInRange(today),
                        onEdit: () => _editHabit(context, habit),
                        onDelete: () => _deleteHabit(context, habit),
                      ),
                    ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => _addHabit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageHabitCard extends StatelessWidget {
  const _ManageHabitCard({
    required this.habit,
    required this.weeklyCount,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int weeklyCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final streak = habit.streakOn(DateTime.now());
    final perfect = weeklyCount == 7;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: perfect
                  ? semantic.successContainer
                  : colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(
              habit.emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 23, height: 1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  perfect
                      ? 'Every day this week'
                      : '$weeklyCount of 7 this week',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: perfect ? semantic.success : colors.onSurfaceVariant,
                    fontWeight: perfect ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (streak > 0) ...[
                  const SizedBox(height: 3),
                  Text(
                    streak == 1 ? '1 day streak' : '$streak day streak',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Habit options',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'edit',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.edit_rounded),
                  title: Text('Edit'),
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.error,
                  ),
                  title: Text('Delete', style: TextStyle(color: colors.error)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.eco_rounded,
              size: 30,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Start your routine',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Choose one small habit. You can always add more later.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
