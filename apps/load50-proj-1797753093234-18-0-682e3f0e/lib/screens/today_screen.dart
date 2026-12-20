import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_helpers.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('Load 18-0'),
          actions: <Widget>[
            IconButton(
              onPressed: () => showHabitEditor(context),
              tooltip: 'Add habit',
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      friendlyDate(now),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DailyProgressCard(store: store),
              const SizedBox(height: 24),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist,
                  title: 'Start your first checklist',
                  message:
                      'Add a daily habit and it will show up here, ready to tick off.',
                  actionLabel: 'Add your first habit',
                  onAction: () => showHabitEditor(context),
                )
              else ...<Widget>[
                _SectionHeader(
                  title: "Today's checklist",
                  trailing: '${store.completedToday} of ${habits.length} done',
                ),
                const SizedBox(height: 8),
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: HabitTile(
                      habit: habit,
                      onToggle: () => store.toggleToday(habit),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditor(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(width: 8),
        Text(
          trailing,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
