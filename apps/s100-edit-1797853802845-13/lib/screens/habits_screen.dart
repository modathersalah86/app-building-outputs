import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/count_pill.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/section_header.dart';

enum _HabitAction { edit, remove }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My habits'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: 'Add habit',
              onPressed: () => showHabitEditorSheet(context, store: store),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Text(
            'Shape a routine that fits your real days. Tap a habit to edit it.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (habits.isEmpty)
            EmptyState(
              icon: Icons.spa_outlined,
              title: 'No habits yet',
              message:
                  'Start with one action you can repeat tomorrow. You can grow the list later.',
              action: FilledButton.icon(
                onPressed: () => showHabitEditorSheet(context, store: store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a habit'),
              ),
            )
          else ...<Widget>[
            FilledButton.icon(
              onPressed: () => showHabitEditorSheet(context, store: store),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Your routine',
              trailing: CountPill(
                label:
                    habits.length == 1 ? '1 habit' : '${habits.length} habits',
              ),
            ),
            const SizedBox(height: 12),
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitManageCard(habit: habit, store: store),
              ),
          ],
        ],
      ),
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDoneToday(habit);
    final int streak = store.streakFor(habit);
    final Color tone = habitToneColor(habit.tone, scheme);
    final Color success = AppTheme.success(theme.brightness);

    Future<void> edit() {
      return showHabitEditorSheet(context, store: store, habit: habit);
    }

    Future<void> remove() => _confirmDelete(context, store, habit);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        onTap: edit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: habitToneSurface(habit.tone, scheme),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(habit.icon, color: tone, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: <Widget>[
                        _Meta(
                          icon: streak > 0
                              ? Icons.local_fire_department_rounded
                              : Icons.eco_outlined,
                          label: streak > 0
                              ? '$streak day streak'
                              : 'No streak yet',
                          color: streak > 0 ? tone : scheme.onSurfaceVariant,
                        ),
                        _Meta(
                          icon: done
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          label: done ? 'Done today' : 'Not yet today',
                          color: done ? success : scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (_HabitAction action) {
                  switch (action) {
                    case _HabitAction.edit:
                      edit();
                    case _HabitAction.remove:
                      remove();
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_HabitAction>>[
                    const PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Edit habit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.remove,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Remove habit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: scheme.error),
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
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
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
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: Text('Remove ${habit.name}?'),
        content: const Text(
          'Its checkmarks for this session will be cleared too.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep habit'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('Remove'),
          ),
        ],
      );
    },
  );

  if (confirmed != true) {
    return;
  }

  store.deleteHabit(habit.id);
  HapticFeedback.mediumImpact();

  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('${habit.name} removed')));
}
