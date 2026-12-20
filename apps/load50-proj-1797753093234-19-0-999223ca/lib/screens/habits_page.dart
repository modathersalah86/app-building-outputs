import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_visuals.dart';

enum _HabitAction { edit, delete }

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.controller});

  final HabitTrackerController controller;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: colors.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-in history will be cleared too. You can undo right after.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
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

    if (confirmed != true || !context.mounted) {
      return;
    }
    final DeletedHabit? deleted = controller.deleteHabit(habit.id);
    if (deleted == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            controller.restoreHabit(deleted);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  void _handleAction(
    BuildContext context,
    Habit habit,
    _HabitAction action,
  ) {
    switch (action) {
      case _HabitAction.edit:
        unawaited(openHabitEditor(context, controller, habit: habit));
      case _HabitAction.delete:
        unawaited(_confirmDelete(context, habit));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final List<Habit> habits = controller.habits;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Habits'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.playlist_add_rounded,
                    title: 'No habits yet',
                    message:
                        'Add the first thing you want to check off each day. You can change the schedule whenever you like.',
                    actionLabel: 'New habit',
                    actionIcon: Icons.add_rounded,
                    onAction: () => openHabitEditor(context, controller),
                  )
                else ...<Widget>[
                  Text(
                    'Your routine',
                    style: text.titleLarge?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    habits.length == 1
                        ? '1 habit in your routine. Tap it to edit, or use its menu to delete.'
                        : '${habits.length} habits in your routine. Tap one to edit, or use its menu to delete.',
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitCard(
                        key: ValueKey<String>(habit.id),
                        habit: habit,
                        streak: controller.streakFor(habit),
                        onEdit: () => unawaited(
                          openHabitEditor(
                            context,
                            controller,
                            habit: habit,
                          ),
                        ),
                        onAction: (_HabitAction action) =>
                            _handleAction(context, habit, action),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => openHabitEditor(context, controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    super.key,
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onAction,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final ValueChanged<_HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final String streakLabel = streak == 0
        ? 'No streak yet'
        : '${streak == 1 ? '1-day' : '$streak-day'} streak';

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  HabitIconTile(
                    icon: habit.icon,
                    color: habit.color,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            style: text.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          if (habit.cue.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 3),
                            Text(
                              habit.cue,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<_HabitAction>(
                    tooltip: 'More options for ${habit.name}',
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                    onSelected: onAction,
                    itemBuilder: (BuildContext context) {
                      return <PopupMenuEntry<_HabitAction>>[
                        PopupMenuItem<_HabitAction>(
                          value: _HabitAction.edit,
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.edit_outlined, size: 22),
                              const SizedBox(width: 12),
                              Text('Edit', style: text.bodyLarge),
                            ],
                          ),
                        ),
                        PopupMenuItem<_HabitAction>(
                          value: _HabitAction.delete,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 22,
                                color: colors.error,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Delete',
                                style: text.bodyLarge?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _MetaChip(
                      icon: Icons.event_repeat_rounded,
                      label: habit.scheduleLabel,
                    ),
                    _MetaChip(
                      icon: streak > 0
                          ? Icons.local_fire_department_rounded
                          : Icons.local_fire_department_outlined,
                      label: streakLabel,
                      highlight: streak > 0,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color background =
        highlight ? colors.tertiaryContainer : colors.surfaceContainerHigh;
    final Color foreground =
        highlight ? colors.onTertiaryContainer : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
