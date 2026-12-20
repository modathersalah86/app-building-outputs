import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.onAddHabit,
  });

  final Future<void> Function() onAddHabit;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime? _selectedDate;

  Future<void> _handleAddHabit() async {
    await widget.onAddHabit();
    if (!mounted) return;
    setState(() => _selectedDate = null);
  }

  void _toggleHabit(HabitStore store, Habit habit, DateTime date) {
    final nowDone = store.toggleCompletion(habit.id, date);
    if (nowDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }

    if (!nowDone) return;
    final total = store.totalOn(date);
    final done = store.completedCountOn(date);
    if (total == 0 || done != total) return;

    final messenger = ScaffoldMessenger.of(context);
    final isToday = dateKey(date) == dateKey(store.today);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isToday
                ? 'All habits checked off for today.'
                : 'All habits checked off for ${formatCompactDate(date)}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final today = store.today;
    final selected = _selectedDate ?? today;
    final isToday = dateKey(selected) == dateKey(today);
    final dayHabits = store.habitsFor(selected);
    final done = store.completedCountOn(selected);
    final total = dayHabits.length;
    final hasHabits = !store.isEmpty;

    return CustomScrollView(
      slivers: [
        const SliverAppBar(title: Text('Load 3-1')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!hasHabits)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Your day starts with one small habit',
                    message:
                        'Add a habit you can repeat each day. It will show up here as a simple checklist.',
                    action: FilledButton.icon(
                      onPressed: _handleAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  )
                else ...[
                  if (total > 0) ...[
                    _SummaryCard(
                      date: selected,
                      done: done,
                      total: total,
                      isToday: isToday,
                    ),
                    const SizedBox(height: 20),
                  ],
                  _DateStrip(
                    store: store,
                    today: today,
                    selected: selected,
                    onSelected: (date) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedDate = date);
                    },
                  ),
                  const SizedBox(height: 24),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.event_available_rounded,
                      title: 'A quiet day',
                      message: 'No habits were scheduled for this day.',
                      action: FilledButton.icon(
                        onPressed: () => setState(() => _selectedDate = null),
                        icon: const Icon(Icons.today_rounded),
                        label: const Text('Back to today'),
                      ),
                    )
                  else ...[
                    _ChecklistHeader(
                      title: _checklistTitle(selected, today, isToday),
                      done: done,
                      total: total,
                    ),
                    const SizedBox(height: 12),
                    for (final habit in dayHabits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HabitCheckTile(
                          habit: habit,
                          completed: habit.isCompletedOn(selected),
                          onToggle: () => _toggleHabit(store, habit, selected),
                        ),
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _handleAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _checklistTitle(DateTime selected, DateTime today, bool isToday) {
    if (isToday) return "Today's checklist";
    final difference = daysBetween(selected, today);
    if (difference == 1) return "Yesterday's checklist";
    return 'Checklist for ${formatCompactDate(selected)}';
  }
}

class _Moment {
  const _Moment(this.title, this.message);

  final String title;
  final String message;
}

_Moment _momentFor(int done, int total, bool isToday) {
  if (done == 0) {
    return _Moment(
      'A fresh start',
      isToday
          ? 'Check off your first habit when you are ready.'
          : 'Nothing was checked off on this day.',
    );
  }
  if (done == total) {
    return _Moment(
      'All done',
      isToday
          ? 'Every habit checked off. Enjoy the momentum.'
          : 'A perfect day, fully checked off.',
    );
  }
  if (done * 2 < total) {
    return _Moment(
      'Nice start',
      '$done of $total habits done. Keep going at your own pace.',
    );
  }
  if (done * 2 == total) {
    return _Moment(
      'Halfway there',
      '$done of $total habits done. One small step at a time.',
    );
  }
  return _Moment(
    'Almost there',
    '$done of $total habits done. Finish strong.',
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.date,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final moment = _momentFor(done, total, isToday);
    final dateLabel = isToday
        ? 'Today, ${formatMonthShort(date)} ${date.day}'
        : formatFullDate(date);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dateLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _ProgressRing(
                progress: total == 0 ? 0 : done / total,
                done: done,
                total: total,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            moment.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            moment.message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.done,
    required this.total,
  });

  final double progress;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final percent = (progress * 100).round();

    return Semantics(
      label: '$done of $total habits complete, $percent percent',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 68,
          height: 68,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      color: scheme.onPrimaryContainer,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.18),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.store,
    required this.today,
    required this.selected,
    required this.onSelected,
  });

  final HabitStore store;
  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final dates = List.generate(7, (index) => addDays(today, index - 6));
    return Semantics(
      container: true,
      label: 'Last seven days',
      child: Row(
        children: [
          for (final date in dates)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _DayChip(
                  date: date,
                  isToday: dateKey(date) == dateKey(today),
                  isSelected: dateKey(date) == dateKey(selected),
                  done: store.completedCountOn(date),
                  total: store.totalOn(date),
                  onTap: () => onSelected(date),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    final secondaryForeground =
        isSelected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final side = isSelected
        ? BorderSide.none
        : BorderSide(
            color: isToday
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.55),
            width: isToday ? 1.5 : 1,
          );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: side,
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${formatFullDate(date)}${isToday ? ', today' : ''}. $done of $total habits done.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: isSelected ? scheme.primary : scheme.surfaceContainerLow,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatWeekdayNarrow(date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: secondaryForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 14,
                    child: Center(
                      child: done == 0
                          ? const SizedBox.shrink()
                          : done == total
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: foreground,
                                )
                              : Icon(
                                  Icons.circle,
                                  size: 7,
                                  color: foreground,
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({
    required this.title,
    required this.done,
    required this.total,
  });

  final String title;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$done of $total',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
