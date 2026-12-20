import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';

const _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun'
];

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) async {
    await showHabitEditor(context, store);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit added to your daily checklist')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final rates = store.weeklyRates(today);
    final average =
        rates.isEmpty ? 0.0 : rates.reduce((a, b) => a + b) / rates.length;
    final checkIns = store.weeklyCheckIns(today);
    final perfectDays = store.perfectDays(end: today);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Insights')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  'Your last seven days at a glance',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                if (store.isEmpty)
                  _EmptyInsights(onAdd: () => _addHabit(context))
                else ...[
                  _WeeklyCard(
                    rates: rates,
                    average: average,
                    checkIns: checkIns,
                    totalHabits: store.habits.length,
                  ),
                  const SizedBox(height: 24),
                  Text('At a glance', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: width,
                            child: _StatCard(
                              icon: Icons.local_fire_department_rounded,
                              label: 'Best streak',
                              value: store.bestStreak == 1
                                  ? '1 day'
                                  : '${store.bestStreak} days',
                              tone: _StatTone.warm,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _StatCard(
                              icon: Icons.check_circle_rounded,
                              label: 'This week',
                              value: '$checkIns check-ins',
                              tone: _StatTone.success,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _StatCard(
                              icon: Icons.event_available_rounded,
                              label: 'Perfect days',
                              value: perfectDays == 1
                                  ? '1 day'
                                  : '$perfectDays days',
                              tone: _StatTone.primary,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _StatCard(
                              icon: Icons.done_all_rounded,
                              label: 'All time',
                              value: store.totalCheckIns == 1
                                  ? '1 check-in'
                                  : '${store.totalCheckIns} check-ins',
                              tone: _StatTone.neutral,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Habit by habit',
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      Text(
                        'Last 7 days',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final habit in store.habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HabitBreakdown(
                        habit: habit,
                        completed: habit.completionsInRange(today),
                      ),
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

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.rates,
    required this.average,
    required this.checkIns,
    required this.totalHabits,
  });

  final List<double> rates;
  final double average;
  final int checkIns;
  final int totalHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = dateOnly(DateTime.now());
    final checkInLabel = checkIns == 1 ? '1 check-in' : '$checkIns check-ins';
    final habitLabel = totalHabits == 1 ? '1 habit' : '$totalHabits habits';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly completion',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$checkInLabel across $habitLabel',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(average * 100).round()}%',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    'average',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 158,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < rates.length; index++)
                  Expanded(
                    child: _ChartBar(
                      rate: rates[index],
                      label: _weekdaysShort[
                          today.subtract(Duration(days: 6 - index)).weekday -
                              1],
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

class _ChartBar extends StatelessWidget {
  const _ChartBar({required this.rate, required this.label});

  final double rate;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final isComplete = rate >= 1;

    return Semantics(
      label: '$label, ${(rate * 100).round()} percent complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${(rate * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color:
                      isComplete ? semantic.success : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              width: 20,
              height: 8 + (rate.clamp(0.0, 1.0) * 82),
              decoration: BoxDecoration(
                color: isComplete
                    ? semantic.success
                    : colors.primary.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StatTone { primary, success, warm, neutral }

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String value;
  final _StatTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);

    final (background, foreground) = switch (tone) {
      _StatTone.primary => (colors.primaryContainer, colors.onPrimaryContainer),
      _StatTone.success => (
          semantic.successContainer,
          semantic.onSuccessContainer,
        ),
      _StatTone.warm => (
          colors.tertiaryContainer,
          colors.onTertiaryContainer,
        ),
      _StatTone.neutral => (
          colors.surfaceContainerHighest,
          colors.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: foreground),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({required this.habit, required this.completed});

  final Habit habit;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final rate = completed / 7;
    final isComplete = completed == 7;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(
              habit.emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 21, height: 1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed/7',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isComplete
                            ? semantic.success
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 7,
                    color: isComplete ? semantic.success : colors.primary,
                    backgroundColor: colors.surfaceContainerHighest,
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

class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.insights_rounded,
              size: 30,
              color: colors.onTertiaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Insights need a habit',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Create your first habit and your weekly rhythm will appear here.',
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
