import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, toggleActive, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openEditor(BuildContext context, {Habit? habit}) async {
    final draft = await showHabitEditor(context, store: store, initial: habit);
    if (draft == null || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    if (habit == null) {
      store.addHabit(draft);
    } else {
      store.updateHabit(habit.id, draft);
    }
  }

  void _toggleActive(BuildContext context, Habit habit) {
    final messenger = ScaffoldMessenger.of(context);
    final makingActive = !habit.isActive;
    HapticFeedback.selectionClick();
    store.setActive(habit.id, makingActive);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          makingActive ? '${habit.name} resumed' : '${habit.name} paused',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.setActive(habit.id, !makingActive),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'This removes the habit and its check-in history. You can undo this right after.',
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

    final messenger = ScaffoldMessenger.of(context);
    final index = store.habits.indexWhere((item) => item.id == habit.id);
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removed, index),
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    Habit habit,
    _HabitAction action,
  ) async {
    if (action == _HabitAction.edit) {
      await _openEditor(context, habit: habit);
      return;
    }
    if (action == _HabitAction.toggleActive) {
      _toggleActive(context, habit);
      return;
    }
    await _confirmDelete(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = store.activeHabits;
    final paused = store.pausedHabits;
    final hasAnyHabits = store.habits.isNotEmpty;

    final List<Widget> content = <Widget>[
      Text(
        'Build routines that stick',
        style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
    ];

    if (!hasAnyHabits) {
      content.add(
        EmptyState(
          icon: Icons.checklist_rounded,
          title: 'No habits yet',
          message: 'Start with one small routine you can repeat every day.',
          actionLabel: 'Add a habit',
          actionIcon: Icons.add_rounded,
          onAction: () => _openEditor(context),
        ),
      );
    } else {
      content.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      );
      content.add(const SizedBox(height: 24));

      if (active.isNotEmpty) {
        content.add(_SectionHeader(title: 'Active', count: active.length));
        content.add(const SizedBox(height: 8));
        for (final habit in active) {
          content.add(
            _HabitRow(
              habit: habit,
              store: store,
              onAction: (action) => _handleAction(context, habit, action),
            ),
          );
          content.add(const SizedBox(height: 8));
        }
        content.add(const SizedBox(height: 12));
      } else {
        content.add(
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.pause_circle_outline, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'All habits are paused. Resume one below or add a new habit.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        content.add(const SizedBox(height: 24));
      }

      if (paused.isNotEmpty) {
        content.add(_SectionHeader(title: 'Paused', count: paused.length));
        content.add(const SizedBox(height: 8));
        for (final habit in paused) {
          content.add(
            _HabitRow(
              habit: habit,
              store: store,
              onAction: (action) => _handleAction(context, habit, action),
            ),
          );
          content.add(const SizedBox(height: 8));
        }
      }
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverList.list(children: content),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      header: true,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.store,
    required this.onAction,
  });

  final Habit habit;
  final HabitStore store;
  final ValueChanged<_HabitAction> onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final tone = habit.tone.resolve(scheme, colors);
    final streak = habit.currentStreak(store.today);
    final streakLabel = streak > 0
        ? '$streak day${streak == 1 ? '' : 's'} streak'
        : 'No streak yet';
    final subtitle = habit.isActive
        ? '${habit.dayPart.label} · $streakLabel'
        : '${habit.dayPart.label} · Paused. History kept.';

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: ListTile(
        onTap: () => onAction(_HabitAction.edit),
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
        minVerticalPadding: 8,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: tone.container,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(habit.icon, size: 24, color: tone.onContainer),
        ),
        title: Text(
          habit.name,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: habit.isActive ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: PopupMenuButton<_HabitAction>(
          tooltip: 'Options for ${habit.name}',
          icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
          onSelected: onAction,
          itemBuilder: (context) {
            return <PopupMenuEntry<_HabitAction>>[
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.edit,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    const Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.toggleActive,
                child: Row(
                  children: <Widget>[
                    Icon(
                      habit.isActive
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Text(habit.isActive ? 'Pause' : 'Resume'),
                  ],
                ),
              ),
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.delete,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Delete',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      ),
    );
  }
}
