import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/emoji_avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_actions.dart';
import '../widgets/weekly_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Insights')),
          body: store.isEmpty
              ? EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Your progress will show up here',
                  message:
                      'Add a habit and check it off to see weekly consistency and streaks.',
                  actionLabel: 'Add your first habit',
                  onAction: () => addHabitFlow(context, store),
                )
              : _InsightsContent(store: store, theme: theme, scheme: scheme),
        );
      },
    );
  }
}

class _InsightsContent extends StatelessWidget {
  const _InsightsContent({
    required this.store,
    required this.theme,
    required this.scheme,
  });

  final HabitStore store;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final DateTime today = store.today;
    final int percent = (store.weeklyProgress * 100).round();
    final int streak = store.bestStreak;
    final List<Habit> habits = store.habits;
    final Color success = AppColors.success(theme.brightness);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Last 7 days',
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Weekly consistency',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$percent%',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${store.weeklyCheckIns} of ${store.weeklyPossible} check-ins completed',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: store.weeklyProgress,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: store.weeklyProgress >= 1 ? success : scheme.primary,
                  ),
                ),
                const SizedBox(height: 20),
                WeeklyChart(store: store),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    color: scheme.onTertiaryContainer,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Best current streak',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak == 1 ? '1 day' : '$streak days',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak > 0
                            ? 'Keep it alive with one check today.'
                            : 'Check off a habit to start a streak.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'By habit',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (int index = 0; index < habits.length; index += 1) ...<Widget>[
          _HabitWeekCard(habit: habits[index], today: today),
          if (index != habits.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Progress is based on the last seven days, including today.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = AppColors.success(theme.brightness);
    final List<bool> days = habit.recentDays(today, 7);
    final int weekly = days.where((bool done) => done).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            EmojiAvatar(
              emoji: habit.emoji,
              colorIndex: habit.colorIndex,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (int index = 0; index < days.length; index += 1) ...<Widget>[
                          _DayDot(
                            done: days[index],
                            day: addDays(today, -(days.length - 1 - index)),
                            success: success,
                            scheme: scheme,
                          ),
                          if (index != days.length - 1)
                            const SizedBox(width: 5),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$weekly/7',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.done,
    required this.day,
    required this.success,
    required this.scheme,
  });

  final bool done;
  final DateTime day;
  final Color success;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: '${weekdayShort(day)}: ${done ? 'done' : 'not done'}',
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done ? success : Colors.transparent,
          shape: BoxShape.circle,
          border: done
              ? null
              : Border.all(color: scheme.outlineVariant, width: 1.6),
        ),
        child: done
            ? Icon(
                Icons.check_rounded,
                size: 14,
                color: isDark ? const Color(0xFF10241A) : Colors.white,
              )
            : null,
      ),
    );
  }
}
