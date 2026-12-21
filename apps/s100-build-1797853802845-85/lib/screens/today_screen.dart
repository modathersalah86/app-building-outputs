import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onManageHabits,
  });

  final HabitStore store;
  final VoidCallback onManageHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final now = DateTime.now();
          final total = store.total;
          final done = store.completedToday;
          final progress = store.todayProgress;
          final allDone = store.allDoneToday;

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                pinned: true,
                title: const Text('Today'),
                actions: [
                  IconButton(
                    tooltip: 'Manage habits',
                    onPressed: onManageHabits,
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.spa_rounded,
                            size: 18,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'STRESS 85',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                              letterSpacing: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            formatLongDate(now),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _TodayProgressCard(
                      done: done,
                      total: total,
                      progress: progress,
                      allDone: allDone,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        if (total > 0) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$done of $total',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (store.isEmpty)
                      EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'Your checklist is empty',
                        message: 'Add one small habit you can repeat today.',
                        actionLabel: 'Add a habit',
                        onAction: () => showAddHabitSheet(context, store),
                      )
                    else ...[
                      for (final habit in store.habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitCard(habit: habit, store: store),
                        ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => showAddHabitSheet(context, store),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = AppColors.successOf(context);
    final ringColor = allDone ? success : scheme.primary;
    final title = total == 0
        ? 'A fresh start'
        : allDone
            ? 'All done for today'
            : 'Keep going';
    final subtitle = total == 0
        ? 'Add a habit to begin your daily checklist.'
        : allDone
            ? 'Every habit is checked off. Enjoy the rest of your day.'
            : '$done of $total habits complete. One check at a time.';
    final tinted = allDone
        ? Color.alphaBlend(
            success.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.20 : 0.10,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return Card(
      color: tinted,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: ringColor,
                      ),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (allDone) ...[
                        Icon(Icons.celebration_rounded, size: 18, color: success),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
