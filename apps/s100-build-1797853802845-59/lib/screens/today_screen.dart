import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/day.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime today = store.today;
        final DateTime selected = store.selectedDate;
        final List<Habit> habits = store.habits;
        final int done = store.doneCountOn(selected);
        final int total = habits.length;
        final double progress = store.progressOn(selected);
        final bool allDone = store.allDoneOn(selected);
        final bool isToday = isSameDay(selected, today);
        final List<DateTime> days = [
          for (var i = 6; i >= 0; i--) addDays(today, -i),
        ];

        return Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverAppBar.large(
                    title: const Text('Today'),
                    backgroundColor: scheme.surface,
                    surfaceTintColor: Colors.transparent,
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _WeekStrip(
                            days: days,
                            selected: selected,
                            today: today,
                            onSelected: (DateTime day) {
                              HapticFeedback.selectionClick();
                              store.selectDate(day);
                            },
                          ),
                          const SizedBox(height: 16),
                          _ProgressCard(
                            dateLabel: isToday
                                ? 'Today, ${formatLongDay(selected)}'
                                : formatLongDay(selected),
                            done: done,
                            total: total,
                            progress: progress,
                            allDone: allDone,
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                'Daily checklist',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              if (total > 0)
                                TextButton.icon(
                                  onPressed: () {
                                    HapticFeedback.mediumImpact();
                                    store.toggleAllOn(selected);
                                  },
                                  icon: Icon(
                                    allDone
                                        ? Icons.restart_alt
                                        : Icons.done_all,
                                    size: 18,
                                  ),
                                  label: Text(
                                    allDone ? 'Clear day' : 'Mark all done',
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  if (habits.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: _EmptyChecklist(),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList.builder(
                        itemCount: habits.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Habit habit = habits[index];
                          return HabitTile(
                            habit: habit,
                            date: selected,
                            onToggle: () {
                              HapticFeedback.selectionClick();
                              store.toggleHabit(habit.id, selected);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add),
                    label: Text(
                      total == 0 ? 'Create your first habit' : 'New habit',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final DateTime day = days[index];
          final bool isSelected = isSameDay(day, selected);
          final bool isToday = isSameDay(day, today);
          final Color foreground =
              isSelected ? scheme.onPrimary : scheme.onSurface;

          return Semantics(
            button: true,
            selected: isSelected,
            label: '${formatLongDay(day)}${isToday ? ', today' : ''}',
            child: ExcludeSemantics(
              child: Material(
                color:
                    isSelected ? scheme.primary : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onSelected(day),
                  child: SizedBox(
                    width: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekdayInitial(day),
                            style: textTheme.labelSmall?.copyWith(
                              color: isSelected
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${day.day}',
                            style: textTheme.titleMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isToday
                                  ? (isSelected
                                      ? scheme.onPrimary
                                      : scheme.primary)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.dateLabel,
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final String dateLabel;
  final int done;
  final int total;
  final double progress;
  final bool allDone;

  String get _title {
    if (total == 0) {
      return 'Nothing to check yet';
    }
    if (allDone) {
      return 'All done';
    }
    return '$done of $total complete';
  }

  String get _message {
    if (total == 0) {
      return 'Add a habit and it will appear here as a daily check.';
    }
    if (allDone) {
      return 'Every habit checked. Enjoy the rest of your day.';
    }
    if (progress >= 0.5) {
      return 'More than halfway there. Keep going.';
    }
    if (progress > 0) {
      return 'A good start. One habit at a time.';
    }
    return 'Pick one small habit to begin.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppColors appColors = context.appColors;
    final int percent = (progress * 100).round();
    final Color accent = allDone ? appColors.success : scheme.primary;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Semantics(
                  label: 'Daily progress',
                  value: '$percent percent',
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: accent,
                        ),
                        Center(
                          child: Text(
                            '$percent%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.playlist_add_check_circle_outlined,
              size: 36,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'A fresh page',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Create a habit and it will show up here as a daily check. '
            'Start with something small and repeatable.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
