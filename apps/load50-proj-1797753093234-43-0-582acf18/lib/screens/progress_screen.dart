import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/week_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Progress grows from small check-ins',
                  message:
                      'Add a habit and check in for a few days. Your weekly rhythm will show up here.',
                  actionLabel: 'Go to today',
                  actionIcon: Icons.arrow_forward_rounded,
                  onAction: onGoToToday,
                ),
              ],
            ),
          ),
        ],
      );
    }

    final week = store.lastSevenDays;
    final weekCheckIns = store.weekCheckIns();
    final possible = habits.length * week.length;
    final weekRatio = possible == 0 ? 0.0 : weekCheckIns / possible;
    final todayRatio = store.completionRatio(store.today);

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'Last 7 days',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$weekCheckIns of $possible check-ins completed.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              WeekChart(store: store, week: week),
              const SizedBox(height: 20),
              _StatsGrid(store: store, todayRatio: todayRatio),
              const SizedBox(height: 20),
              _MomentumCard(ratio: weekRatio),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onGoToToday,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text("Open today's checklist"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store, required this.todayRatio});

  final HabitStore store;
  final double todayRatio;

  @override
  Widget build(BuildContext context) {
    final best = store.bestStreak();
    final stats = <(String, String)>[
      ('Today', '${(todayRatio * 100).round()}%'),
      ('Best streak', best == 1 ? '1 day' : '$best days'),
      ('Check-ins', '${store.totalCheckIns()}'),
      ('Habits', '${store.habits.length}'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final stat in stats)
              SizedBox(
                width: cardWidth,
                child: _StatCard(label: stat.$1, value: stat.$2),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MomentumCard extends StatelessWidget {
  const _MomentumCard({required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strong = ratio >= 0.7;

    final String message;
    if (ratio >= 0.8) {
      message = 'Strong week. Your routines are sticking.';
    } else if (ratio >= 0.5) {
      message = 'Good momentum. Keep the chain going.';
    } else if (ratio > 0) {
      message = 'Every check-in adds up. Keep it small and steady.';
    } else {
      message = 'A quiet week so far. Pick one habit and begin.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: strong
            ? scheme.success.withValues(alpha: 0.12)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: strong
              ? scheme.success.withValues(alpha: 0.4)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ratio >= 0.5 ? Icons.trending_up_rounded : Icons.spa_outlined,
            color: strong ? scheme.success : scheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly momentum',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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
