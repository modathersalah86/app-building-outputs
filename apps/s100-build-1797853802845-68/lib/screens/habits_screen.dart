import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed for this session.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        return CustomScrollView(
          key: const Key('habits-screen'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('Habits'),
              actions: [
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: () => showHabitEditorSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'YOUR ROUTINE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Small actions, repeated.',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add, edit, or remove the habits on your daily checklist.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyStateCard(
                      icon: Icons.eco_rounded,
                      title: 'No habits yet',
                      message:
                          'Start with one simple action you can repeat each day.',
                      actionLabel: 'Create a habit',
                      onAction: () => showHabitEditorSheet(context, store),
                    )
                  else ...[
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitManageCard(
                          habit: habit,
                          weeklyCount: store.weeklyCountFor(habit),
                          streak: store.streakFor(habit),
                          onEdit: () => showHabitEditorSheet(
                            context,
                            store,
                            habit: habit,
                          ),
                          onDelete: () => _confirmDelete(context, habit),
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () => showHabitEditorSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.weeklyCount,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int weeklyCount;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                habit.emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 26),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$weeklyCount of 7 days complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: weeklyCount / 7,
                      minHeight: 6,
                      color: palette.success,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: streak > 0
                            ? palette.warning
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          streakLabel(streak),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<_HabitMenuAction>(
              tooltip: 'Habit options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (action) {
                HapticFeedback.selectionClick();
                switch (action) {
                  case _HabitMenuAction.edit:
                    onEdit();
                    break;
                  case _HabitMenuAction.delete:
                    onDelete();
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _HabitMenuAction.edit,
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded),
                      SizedBox(width: 12),
                      Text('Edit habit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _HabitMenuAction.delete,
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
          ],
        ),
      ),
    );
  }
}
