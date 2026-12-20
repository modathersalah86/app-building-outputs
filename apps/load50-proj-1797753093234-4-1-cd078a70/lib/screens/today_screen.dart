import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime now = DateTime.now();
        final DateTime today = dateOnly(now);
        final List<Habit> habits = store.habits;
        final int total = habits.length;

        if (total == 0) {
          return EmptyState(
            icon: Icons.wb_sunny_outlined,
            title: 'Build your daily rhythm',
            message:
                'Add a habit you want to repeat each day. Check it off here when it is done.',
            actionLabel: 'Add a habit',
            onAction: onAddHabit,
          );
        }

        final int done = store.doneOn(today);
        final bool allDone = done == total;
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Text(
              'Load 4-1',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _greeting(now.hour),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              MaterialLocalizations.of(context).formatFullDate(now),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _ProgressCard(done: done, total: total),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Daily checklist',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$done/$total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final Habit habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HabitChecklistTile(
                  habit: habit,
                  today: today,
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    final bool nowDone = store.toggleHabit(habit.id, today);
                    if (nowDone && store.doneOn(today) == store.habitCount) {
                      HapticFeedback.mediumImpact();
                    }
                  },
                ),
              ),
            if (allDone) const _AllDoneCard(),
          ],
        );
      },
    );
  }
}

String _greeting(int hour) {
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = AppColors.of(context);
    final double progress = total == 0 ? 0 : done / total;
    final bool allDone = total > 0 && done == total;
    final int percent = (progress * 100).round();

    final Widget ring = SizedBox(
      width: 98,
      height: 98,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surfaceContainerHighest,
              color: allDone ? appColors.success : scheme.primary,
              semanticsLabel: 'Daily progress, $done of $total habits complete',
              semanticsValue: '$percent',
            ),
          ),
          Text(
            '$percent%',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );

    final Widget info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          allDone ? 'Day complete' : "Today's progress",
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$done of $total habits checked off',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: allDone
                ? appColors.successContainer
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            allDone
                ? 'All clear for today'
                : '${total - done} ${total - done == 1 ? 'habit' : 'habits'} left',
            style: theme.textTheme.labelLarge?.copyWith(
              color: allDone
                  ? appColors.onSuccessContainer
                  : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth < 270) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ring,
                const SizedBox(height: 16),
                info,
              ],
            );
          }
          return Row(
            children: <Widget>[
              ring,
              const SizedBox(width: 20),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors appColors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.celebration_rounded,
            color: appColors.onSuccessContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'All done for today',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: appColors.onSuccessContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Every habit is checked off. Come back tomorrow to keep it going.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: appColors.onSuccessContainer,
                    height: 1.35,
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
