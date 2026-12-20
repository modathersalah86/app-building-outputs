import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

const _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun'
];

const _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _fullDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 18) return 'Good afternoon';
  return 'Good evening';
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _selectedDate = dateOnly(DateTime.now());

  bool get _isToday => dayKey(_selectedDate) == dayKey(DateTime.now());

  Future<void> _addHabit() async {
    final before = widget.store.habits.length;
    await showHabitEditor(context, widget.store);
    if (!mounted) return;
    if (widget.store.habits.length > before) {
      setState(() => _selectedDate = dateOnly(DateTime.now()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Habit added to your daily checklist')),
      );
    }
  }

  void _selectDate(DateTime date) {
    if (dayKey(date) == dayKey(_selectedDate)) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = dateOnly(date));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final habits = widget.store.habits;
    final done = widget.store.completedOn(_selectedDate);
    final total = habits.length;
    final rate = widget.store.completionRateOn(_selectedDate);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title:
                Text(_isToday ? 'Today' : _weekdays[_selectedDate.weekday - 1]),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  _isToday ? _greeting() : 'Looking back',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _fullDate(_selectedDate),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                _ProgressCard(done: done, total: total, rate: rate),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Check-in history',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (!_isToday)
                      TextButton.icon(
                        onPressed: () => _selectDate(DateTime.now()),
                        icon: const Icon(Icons.today_rounded, size: 18),
                        label: const Text('Today'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _DateStrip(
                  store: widget.store,
                  selectedDate: _selectedDate,
                  onSelect: _selectDate,
                ),
                const SizedBox(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily checklist',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isToday
                                ? 'A small check is still progress.'
                                : 'Update your record for this day.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$done/$total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (habits.isEmpty)
                  _EmptyChecklist(onAdd: _addHabit)
                else
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HabitTile(
                        habit: habit,
                        date: _selectedDate,
                        onToggle: () {
                          final completed = widget.store.toggle(
                            habit.id,
                            _selectedDate,
                          );
                          if (completed) {
                            HapticFeedback.lightImpact();
                          } else {
                            HapticFeedback.selectionClick();
                          }
                        },
                      ),
                    ),
                if (habits.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _addHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.rate,
  });

  final int done;
  final int total;
  final double rate;

  String get _message {
    if (total == 0) return 'Start with one small habit.';
    if (done == total) return 'Every habit checked. Nicely done.';
    if (done == 0) return 'A fresh page. Pick one to begin.';
    return 'Momentum looks good. Keep going.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          ProgressRing(
            value: rate,
            size: 92,
            strokeWidth: 9,
            color: colors.primary,
            trackColor: colors.surface.withValues(alpha: 0.55),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(rate * 100).round()}%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                Text(
                  'complete',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Daily progress',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _message,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  total == 0
                      ? 'No habits yet'
                      : '$done of $total habits complete',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.82),
                  ),
                ),
                if (done == total && total > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: semantic.success,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Perfect day',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: semantic.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.store,
    required this.selectedDate,
    required this.onSelect,
  });

  final HabitStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final today = dateOnly(DateTime.now());
    final total = store.habits.length;

    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final date = today.subtract(Duration(days: 6 - index));
          final selected = dayKey(date) == dayKey(selectedDate);
          final done = store.completedOn(date);
          final complete = total > 0 && done == total;

          return Semantics(
            button: true,
            selected: selected,
            label:
                '${_weekdays[date.weekday - 1]} ${date.day}, $done of $total complete',
            child: ExcludeSemantics(
              child: Material(
                color: selected ? colors.primary : colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => onSelect(date),
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 58,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weekdaysShort[date.weekday - 1],
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: selected
                                  ? colors.onPrimary.withValues(alpha: 0.8)
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${date.day}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: selected
                                  ? colors.onPrimary
                                  : colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (complete)
                                Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: selected
                                      ? colors.onPrimary
                                      : semantic.success,
                                ),
                              if (complete) const SizedBox(width: 2),
                              Text(
                                '$done/$total',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  color: selected
                                      ? colors.onPrimary.withValues(alpha: 0.9)
                                      : complete
                                          ? semantic.success
                                          : colors.onSurfaceVariant,
                                ),
                              ),
                            ],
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

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 30,
              color: colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your checklist is empty',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first habit and start with something small.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
