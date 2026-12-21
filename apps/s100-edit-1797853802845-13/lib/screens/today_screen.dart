import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/count_pill.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/section_header.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final String dateLabel = fullDateLabel(store.today);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Today'),
            const SizedBox(height: 2),
            Text(
              dateLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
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
          DailyProgressCard(store: store),
          if (habits.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: store.allDoneToday
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      store.completeRemaining();
                    },
              icon: Icon(
                store.allDoneToday
                    ? Icons.verified_rounded
                    : Icons.done_all_rounded,
              ),
              label: Text(
                store.allDoneToday
                    ? 'All habits complete'
                    : 'Complete remaining',
              ),
            ),
          ],
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Daily checklist',
            trailing: CountPill(
              label: habits.isEmpty
                  ? 'No habits'
                  : '${store.completedToday} of ${store.totalHabits}',
            ),
          ),
          const SizedBox(height: 12),
          if (habits.isEmpty)
            EmptyState(
              icon: Icons.checklist_rounded,
              title: 'A fresh checklist',
              message:
                  'Add one small habit to begin. You can always add more later.',
              action: FilledButton.icon(
                onPressed: () => showHabitEditorSheet(context, store: store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create first habit'),
              ),
            )
          else ...<Widget>[
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HabitChecklistTile(habit: habit, store: store),
              ),
            const SizedBox(height: 4),
            Text(
              'A checked box is a small promise kept. Adjust your list any time.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
