import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/checklist_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.controller});

  final HabitTrackerController controller;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _today = widget.controller.today;
    _selectedDate = _today;
    _weekStart = startOfWeek(_today);
  }

  void _selectDate(DateTime date) {
    if (date.isAfter(_today)) {
      return;
    }
    setState(() {
      _selectedDate = dateOnly(date);
    });
    HapticFeedback.selectionClick();
  }

  void _changeWeek(int delta) {
    final DateTime currentWeekStart = startOfWeek(_today);
    final DateTime nextWeekStart = addDays(_weekStart, delta * 7);
    if (nextWeekStart.isAfter(currentWeekStart)) {
      return;
    }
    final int dayOffset = _selectedDate.weekday - DateTime.monday;
    DateTime nextSelected = addDays(nextWeekStart, dayOffset);
    if (nextSelected.isAfter(_today)) {
      nextSelected = _today;
    }
    setState(() {
      _weekStart = nextWeekStart;
      _selectedDate = nextSelected;
    });
    HapticFeedback.selectionClick();
  }

  void _toggleHabit(Habit habit) {
    final bool completed =
        widget.controller.toggleHabit(habit.id, _selectedDate);
    if (!completed) {
      HapticFeedback.selectionClick();
      return;
    }
    final int total = widget.controller.scheduledHabitsOn(_selectedDate).length;
    final int done = widget.controller.completedCountOn(_selectedDate);
    if (total > 0 && done == total) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  String _eyebrowFor(DateTime date) {
    if (isSameDay(date, _today)) {
      return 'Today';
    }
    if (isSameDay(date, addDays(_today, -1))) {
      return 'Yesterday';
    }
    return weekdayName(date.weekday);
  }

  String _supportingText(int done, int total) {
    if (done == total) {
      return 'Everything is checked off. Nicely carried.';
    }
    if (done == 0) {
      return 'A fresh slate. Start with the easiest one.';
    }
    final int remaining = total - done;
    if (remaining == 1) {
      return 'One more to finish strong.';
    }
    return '$remaining to go. Keep the momentum.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    final List<Habit> habits =
        widget.controller.scheduledHabitsOn(_selectedDate);
    final int total = habits.length;
    final int done = habits
        .where((Habit habit) =>
            widget.controller.isCompleted(habit.id, _selectedDate))
        .length;
    final bool hasAnyHabits = widget.controller.habits.isNotEmpty;
    final bool canGoToNextWeek = _weekStart.isBefore(startOfWeek(_today));

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Load 19-0'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _eyebrowFor(_selectedDate),
                  style: text.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_selectedDate.day} ${monthName(_selectedDate.month)}',
                  style: text.headlineMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 16),
                _WeekStrip(
                  weekStart: _weekStart,
                  selectedDate: _selectedDate,
                  today: _today,
                  controller: widget.controller,
                  canGoToNextWeek: canGoToNextWeek,
                  onPreviousWeek: () => _changeWeek(-1),
                  onNextWeek: () => _changeWeek(1),
                  onSelectDate: _selectDate,
                ),
                const SizedBox(height: 16),
                if (total > 0) ...<Widget>[
                  _LoadCard(
                    done: done,
                    total: total,
                    supportingText: _supportingText(done, total),
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: text.titleLarge?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (total > 0) ...<Widget>[
                      const SizedBox(width: 12),
                      _ChecklistStatus(done: done, total: total),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                if (total == 0)
                  EmptyState(
                    icon: hasAnyHabits
                        ? Icons.event_available_rounded
                        : Icons.playlist_add_rounded,
                    title: hasAnyHabits
                        ? 'A clear day'
                        : 'Start your daily checklist',
                    message: hasAnyHabits
                        ? 'No habits are planned for this day. Add a habit or pick another day above.'
                        : 'Create a habit you can check off in seconds. One small action is enough to begin.',
                    actionLabel:
                        hasAnyHabits ? 'Add a habit' : 'Create a habit',
                    actionIcon: Icons.add_rounded,
                    onAction: () => openHabitEditor(context, widget.controller),
                  )
                else ...<Widget>[
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ChecklistTile(
                        key: ValueKey<String>(habit.id),
                        habit: habit,
                        done: widget.controller.isCompleted(
                          habit.id,
                          _selectedDate,
                        ),
                        onToggle: () => _toggleHabit(habit),
                      ),
                    ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () =>
                        openHabitEditor(context, widget.controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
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

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.weekStart,
    required this.selectedDate,
    required this.today,
    required this.controller,
    required this.canGoToNextWeek,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onSelectDate,
  });

  final DateTime weekStart;
  final DateTime selectedDate;
  final DateTime today;
  final HabitTrackerController controller;
  final bool canGoToNextWeek;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  onPressed: onPreviousWeek,
                  tooltip: 'Previous week',
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    weekSpanLabel(weekStart),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: canGoToNextWeek ? onNextWeek : null,
                  tooltip: 'Next week',
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: List<Widget>.generate(7, (int index) {
                final DateTime date = addDays(weekStart, index);
                return Expanded(
                  child: _DayCell(
                    date: date,
                    selected: isSameDay(date, selectedDate),
                    today: isSameDay(date, today),
                    future: date.isAfter(today),
                    stat: controller.statFor(date),
                    onTap: () => onSelectDate(date),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.today,
    required this.future,
    required this.stat,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool today;
  final bool future;
  final DayStat stat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    final String progressLabel = stat.total == 0
        ? 'No habits scheduled'
        : '${stat.done} of ${stat.total} completed';
    final String semanticLabel =
        '${weekdayName(date.weekday)}, ${formatDayMonthYear(date)}. $progressLabel${selected ? '. Selected' : ''}';

    final Color circleColor = selected
        ? colors.primary
        : today
            ? colors.primary.withValues(alpha: 0.1)
            : Colors.transparent;
    final Color numberColor = selected
        ? colors.onPrimary
        : future
            ? colors.onSurface.withValues(alpha: 0.38)
            : colors.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      enabled: !future,
      label: semanticLabel,
      onTap: future ? null : onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: future ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                weekdayInitial(date.weekday),
                maxLines: 1,
                style: text.labelSmall?.copyWith(
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                  border: today && !selected
                      ? Border.all(color: colors.primary, width: 1.6)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  maxLines: 1,
                  style: text.titleSmall?.copyWith(
                    color: numberColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stat.done > 0
                      ? (selected ? colors.primary : colors.secondary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadCard extends StatelessWidget {
  const _LoadCard({
    required this.done,
    required this.total,
    required this.supportingText,
  });

  final int done;
  final int total;
  final String supportingText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);

    final bool allDone = done == total;
    final int remaining = total - done;
    final int percent = total == 0 ? 0 : ((done / total) * 100).round();
    final String statusLabel =
        allDone ? 'Complete' : (done == 0 ? 'Not started' : 'In progress');
    final IconData statusIcon = allDone
        ? Icons.check_circle_rounded
        : done == 0
            ? Icons.flag_outlined
            : Icons.timelapse_rounded;
    final Color statusBackground = allDone
        ? semantic.successContainer
        : done == 0
            ? colors.surface
            : colors.secondaryContainer;
    final Color statusForeground = allDone
        ? semantic.onSuccessContainer
        : done == 0
            ? colors.onSurfaceVariant
            : colors.onSecondaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily load',
                  style: text.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(statusIcon, size: 16, color: statusForeground),
                    const SizedBox(width: 5),
                    Text(
                      statusLabel,
                      style: text.labelMedium?.copyWith(
                        color: statusForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$done of $total',
                      style: text.headlineSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      supportingText,
                      style: text.bodyMedium?.copyWith(
                        color:
                            colors.onPrimaryContainer.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                value: total == 0 ? 0 : done / total,
                size: 92,
                strokeWidth: 9,
                color: colors.primary,
                trackColor: colors.onPrimaryContainer.withValues(alpha: 0.14),
                center: SizedBox(
                  width: 58,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$percent%',
                      style: text.titleLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!allDone && remaining > 0) ...<Widget>[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 8,
                color: colors.primary,
                backgroundColor:
                    colors.onPrimaryContainer.withValues(alpha: 0.14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChecklistStatus extends StatelessWidget {
  const _ChecklistStatus({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);
    final bool allDone = done == total;

    return Text(
      allDone ? 'All checked' : '${total - done} to go',
      style: theme.textTheme.labelLarge?.copyWith(
        color: allDone ? semantic.success : colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
