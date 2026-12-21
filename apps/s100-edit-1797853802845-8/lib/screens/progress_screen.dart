import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/weekly_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bestStreak = store.bestStreak;
    final weekTotal = store.completionsThisWeek;

    return ListView(
      key: const PageStorageKey<String>('progress-list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: <Widget>[
        Text(
          'Last 7 days',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Each bar shows how much of your checklist you finished that day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: WeeklyChart(store: store),
        ),
        const SizedBox(height: 24),
        Text(
          'Highlights',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _StatCard(
          icon: Icons.local_fire_department_rounded,
          label: 'Best current streak',
          value: bestStreak == 1 ? '1 day' : '$bestStreak days',
        ),
        const SizedBox(height: 10),
        _StatCard(
          icon: Icons.event_available_rounded,
          label: 'Check-ins this week',
          value: '$weekTotal',
        ),
        const SizedBox(height: 10),
        _StatCard(
          icon: Icons.emoji_events_rounded,
          label: 'All-time check-ins',
          value: '${store.totalCompletions}',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onOpenToday,
          icon: const Icon(Icons.today_rounded),
          label: const Text('Open today'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: scheme.onSecondaryContainer, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
