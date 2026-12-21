import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final days = store.lastSevenDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'Tap a day to review',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _DayChip(
                    day: day,
                    selected: sameDay(day.date, store.selectedDate),
                    isToday: sameDay(day.date, store.today),
                    onTap: () => store.selectDate(day.date),
                    primary: scheme.primary,
                    onPrimary: scheme.onPrimary,
                    onSurface: scheme.onSurface,
                    onSurfaceVariant: scheme.onSurfaceVariant,
                    outlineVariant: scheme.outlineVariant,
                    success: palette.success,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.onTap,
    required this.primary,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.success,
  });

  final DayProgress day;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;
  final Color primary;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color success;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasProgress = day.done > 0;
    final dayLabel = weekdayName(day.date);
    final semanticsLabel =
        '$dayLabel, ${shortDate(day.date)}: ${day.done} of ${day.total} complete';

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: semanticsLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected
                ? primary
                : (isToday
                      ? primary.withValues(alpha: 0.10)
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? primary
                  : (isToday
                        ? primary.withValues(alpha: 0.65)
                        : outlineVariant.withValues(alpha: 0.55)),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      weekdayInitial(day.date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? onPrimary : onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${day.date.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: selected ? onPrimary : onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasProgress
                            ? (selected ? onPrimary : success)
                            : Colors.transparent,
                        border: hasProgress
                            ? null
                            : Border.all(
                                color: selected
                                    ? onPrimary.withValues(alpha: 0.45)
                                    : outlineVariant,
                                width: 1.5,
                              ),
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
  }
}
