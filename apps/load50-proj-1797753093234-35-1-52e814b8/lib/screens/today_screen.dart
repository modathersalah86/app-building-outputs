import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_scope.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        emoji: '🌱',
        title: 'Start small',
        message:
            'Pick one habit you can repeat every day. It only takes a minute to set up.',
        action: FilledButton.icon(
          onPressed: () => showHabitEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create your first habit'),
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final remaining = store.remainingToday;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        _ProgressCard(store: store),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              habits.length == 1 ? '1 habit' : '${habits.length} habits',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HabitTile(
              habit: habit,
              day: today,
              onToggle: () {
                HapticFeedback.mediumImpact();
                store.toggle(habit);
              },
            ),
          ),
        const SizedBox(height: 8),
        if (remaining > 0)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              store.markAllComplete();
            },
            icon: const Icon(Icons.done_all_rounded),
            label: const Text('Complete all'),
          )
        else
          const _AllDoneCard(),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final done = store.completedToday;
    final total = store.totalHabits;
    final progress = store.progressToday;
    final remaining = total - done;
    final percent = (progress * 100).round();
    final isComplete = progress >= 1;

    final String message;
    if (isComplete) {
      message = 'Perfect day. Every habit is checked off.';
    } else if (progress == 0) {
      message = 'A fresh start. Pick one habit to begin.';
    } else {
      message = remaining == 1
          ? 'One habit left to complete today.'
          : '$remaining habits left to complete today.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Today's progress",
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$done of $total habits',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isComplete
                      ? palette.successContainer
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (isComplete) ...<Widget>[
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: palette.onSuccessContainer,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      '$percent%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isComplete
                            ? palette.onSuccessContainer
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.habitPalette;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.celebration_rounded,
            color: palette.onSuccessContainer,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'All habits done',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: palette.onSuccessContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Come back tomorrow to keep your streak alive.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.onSuccessContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
