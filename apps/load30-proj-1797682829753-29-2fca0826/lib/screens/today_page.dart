import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// The daily checklist: progress for today plus one tappable row per habit.
class TodayPage extends StatelessWidget {
  const TodayPage({
    super.key,
    required this.controller,
    required this.onAddHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;

  void _toggleHabit(Habit habit) {
    final bool nowDone = controller.toggleCompletion(habit.id);
    if (nowDone && controller.allTodayDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final DateTime today = controller.today;
        final List<Habit> scheduled = controller.habitsScheduledOn(today);
        final int total = scheduled.length;
        final int completed =
            scheduled.where((Habit habit) => habit.isCompletedOn(today)).length;
        final bool hasAnyHabits = controller.habits.isNotEmpty;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Today'),
                pinned: true,
                actions: <Widget>[
                  if (total > 0)
                    AppBarActionButton(
                      label: 'Add habit',
                      icon: Icons.add_rounded,
                      onPressed: onAddHabit,
                    ),
                ],
              ),
              if (!hasAnyHabits)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.spa_outlined,
                    title: 'A fresh start',
                    message:
                        'Build a small daily checklist that fits your rhythm. Add your first habit and check it off one day at a time.',
                    action: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  ),
                )
              else if (total == 0)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.weekend_outlined,
                    title: 'A free day',
                    message:
                        'None of your habits are scheduled for today. Add one for today, or simply enjoy the breather.',
                    action: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  sliver: SliverList.list(
                    children: <Widget>[
                      _DailyProgressCard(
                        date: today,
                        completed: completed,
                        total: total,
                      ),
                      const SizedBox(height: 24),
                      _ChecklistHeader(count: total),
                      const SizedBox(height: 12),
                      for (final Habit habit in scheduled)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitChecklistTile(
                            habit: habit,
                            done: habit.isCompletedOn(today),
                            streak: controller.currentStreak(habit),
                            onToggle: () => _toggleHabit(habit),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitPalette palette = context.habitPalette;
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );

    final double progress = total == 0 ? 0 : completed / total;
    final int percent = (progress * 100).round();
    final bool allDone = total > 0 && completed == total;
    final int remaining = total - completed;

    final String status;
    if (allDone) {
      status = 'All done for today';
    } else if (remaining == 1) {
      status = '1 habit to go';
    } else {
      status = '$remaining habits to go';
    }

    final Color background =
        allDone ? palette.successContainer : scheme.surfaceContainerHigh;
    final Color foreground =
        allDone ? palette.onSuccessContainer : scheme.onSurface;
    final Color secondary =
        allDone ? palette.onSuccessContainer : scheme.onSurfaceVariant;
    final Color accent = allDone ? palette.onSuccessContainer : scheme.primary;
    final Color track = allDone
        ? palette.onSuccessContainer.withValues(alpha: 0.16)
        : scheme.onSurface.withValues(alpha: 0.10);
    final Color indicator =
        allDone ? palette.onSuccessContainer : scheme.primary;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Daily progress for ${localizations.formatFullDate(date)}. '
          '$completed of $total habits done. $status.',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    localizations.formatMediumDate(date),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completed of $total done',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        allDone
                            ? Icons.check_circle_rounded
                            : Icons.auto_awesome_rounded,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          status,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: secondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        double value,
                        Widget? child,
                      ) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: track,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            indicator,
                          ),
                        );
                      },
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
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

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            "Today's checklist",
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          count == 1 ? '1 habit' : '$count habits',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitPalette palette = context.habitPalette;

    final Color iconBackground =
        done ? palette.successContainer : scheme.primaryContainer;
    final Color iconForeground =
        done ? palette.onSuccessContainer : scheme.onPrimaryContainer;
    final Color cardColor = done
        ? Color.alphaBlend(
            palette.successContainer.withValues(alpha: 0.38),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final Color borderColor = done
        ? palette.success.withValues(alpha: 0.55)
        : scheme.outlineVariant.withValues(alpha: 0.7);
    final TextStyle? metaStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        toggled: done,
        child: Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  HabitIconBadge(
                    habit: habit,
                    background: iconBackground,
                    foreground: iconForeground,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            MetaLabel(
                              icon: Icons.local_fire_department_outlined,
                              text: streakLabel(streak),
                              style: metaStyle,
                            ),
                            MetaLabel(
                              icon: done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              text: done ? 'Done today' : 'To do',
                              style: metaStyle,
                              iconColor: done
                                  ? palette.success
                                  : scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? palette.success : scheme.surfaceContainer,
                      border: Border.all(
                        color: done ? palette.success : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: child,
                        );
                      },
                      child: Icon(
                        done ? Icons.check_rounded : Icons.add_rounded,
                        key: ValueKey<bool>(done),
                        size: 26,
                        color:
                            done ? palette.onSuccess : scheme.onSurfaceVariant,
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
