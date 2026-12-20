import 'package:flutter/material.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Stats'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              if (!store.hasHabits)
                EmptyState(
                  icon: Icons.insights,
                  title: 'No stats yet',
                  message:
                      'Add a habit and check it off on the Today tab to see your progress here.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitEditor(context),
                )
              else ...<Widget>[
                _SummaryGrid(store: store),
                const SizedBox(height: 16),
                _WeeklyCard(store: store),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditor(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Plan a new habit'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Stats update as you check off habits on the Today tab.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int percent = (store.todayProgress * 100).round();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                label: 'Total check-ins',
                value: '${store.totalCompletions}',
                icon: Icons.task_alt,
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                label: 'Best streak',
                value: '${store.bestStreak} days',
                icon: Icons.local_fire_department,
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                label: 'Today',
                value: '$percent%',
                icon: Icons.today,
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                label: 'Check-ins this week',
                value: '${store.checkInsThisWeek}',
                icon: Icons.date_range,
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurface,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: foreground, size: 24),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<DayProgress> days = store.lastSevenDays;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child:
                      Text('Last 7 days', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 8),
                Text(
                  '${store.checkInsThisWeek} check-ins',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Share of habits completed each day',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                for (final DayProgress day in days)
                  Expanded(
                    child: _DayBar(
                      progress: day,
                      isToday: store.today == day.day,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.progress, required this.isToday});

  final DayProgress progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic =
        theme.extension<AppSemanticColors>() ?? AppSemanticColors.light;
    final double ratio = progress.ratio;
    final double heightFactor = ratio <= 0 ? 0.06 : ratio;
    final bool complete = ratio >= 1;
    final Color barColor = isToday
        ? (complete ? semantic.success : scheme.primary)
        : (ratio > 0 ? scheme.primary : scheme.surfaceContainerHighest);
    final Color labelColor = isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label:
          '${weekdayName(progress.day)}: ${(ratio * 100).round()} percent complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 120,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: heightFactor,
                  widthFactor: 0.55,
                  child: Container(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayLetter(progress.day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
