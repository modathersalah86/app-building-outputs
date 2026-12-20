import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

/// Rounded square holding the habit's emoji.
class HabitEmojiBadge extends StatelessWidget {
  const HabitEmojiBadge({
    super.key,
    required this.emoji,
    this.size = 48,
    this.backgroundColor,
  });

  final String emoji;
  final double size;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: ExcludeSemantics(
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.5, height: 1),
        ),
      ),
    );
  }
}

/// Compact icon + label pill used for streaks and completion details.
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// The tappable checklist row on the Today screen.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(20);
    final baseColor = scheme.surfaceContainerLow;
    final backgroundColor = completed
        ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.09), baseColor)
        : baseColor;
    final borderColor = completed
        ? scheme.primary.withValues(alpha: 0.34)
        : scheme.outlineVariant.withValues(alpha: 0.55);

    final semanticLabel = StringBuffer()
      ..write(habit.name)
      ..write('. ${habit.timeOfDay.label}, ${habit.scheduleLabel}. ')
      ..write(completed ? 'Done today.' : 'Not done yet.');
    if (streak > 0) {
      semanticLabel.write(' $streak day streak.');
    }

    return Semantics(
      button: true,
      checked: completed,
      label: semanticLabel.toString(),
      hint: completed
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                child: Row(
                  children: <Widget>[
                    HabitEmojiBadge(
                      emoji: habit.emoji,
                      backgroundColor: completed
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              height: 1.2,
                              color: completed
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                              decoration:
                                  completed ? TextDecoration.lineThrough : null,
                              decorationColor: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                '${habit.timeOfDay.label} · ${habit.scheduleLabel}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              if (streak > 0)
                                InfoPill(
                                  icon: Icons.local_fire_department_rounded,
                                  label: '$streak-day streak',
                                  backgroundColor: scheme.tertiaryContainer,
                                  foregroundColor: scheme.onTertiaryContainer,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _CheckMark(completed: completed),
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

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? scheme.primary : Colors.transparent,
        border: completed ? null : Border.all(color: scheme.outline, width: 2),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: completed
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<bool>(true),
                size: 21,
                color: scheme.onPrimary,
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
    );
  }
}

enum _HabitMenuAction { edit, delete }

/// The richer habit card used on the Habits screen.
class HabitListCard extends StatelessWidget {
  const HabitListCard({
    super.key,
    required this.habit,
    required this.today,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final radius = BorderRadius.circular(20);

    final scheduledToday = habit.isScheduledOn(today);
    final completedToday = habit.isCompletedOn(today);
    final streak = habit.currentStreak(today);
    final total = habit.completions.length;

    final Widget statusPill;
    if (!scheduledToday) {
      statusPill = InfoPill(
        icon: Icons.remove_circle_outline_rounded,
        label: 'Not today',
        backgroundColor: scheme.surfaceContainerHighest,
        foregroundColor: scheme.onSurfaceVariant,
      );
    } else if (completedToday) {
      statusPill = InfoPill(
        icon: Icons.check_circle_rounded,
        label: 'Done today',
        backgroundColor: semantic.successContainer,
        foregroundColor: semantic.onSuccessContainer,
      );
    } else {
      statusPill = InfoPill(
        icon: Icons.radio_button_unchecked_rounded,
        label: 'Still to do',
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: radius,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    HabitEmojiBadge(emoji: habit.emoji),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              habit.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                height: 1.2,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${habit.timeOfDay.label} · ${habit.scheduleLabel}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PopupMenuButton<_HabitMenuAction>(
                      tooltip: 'Habit options',
                      position: PopupMenuPosition.under,
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      onSelected: (action) {
                        switch (action) {
                          case _HabitMenuAction.edit:
                            onEdit();
                          case _HabitMenuAction.delete:
                            onDelete();
                        }
                      },
                      itemBuilder: (context) {
                        return <PopupMenuEntry<_HabitMenuAction>>[
                          PopupMenuItem<_HabitMenuAction>(
                            value: _HabitMenuAction.edit,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                const Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem<_HabitMenuAction>(
                            value: _HabitMenuAction.delete,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Delete',
                                  style: TextStyle(color: scheme.error),
                                ),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      statusPill,
                      if (streak > 0)
                        InfoPill(
                          icon: Icons.local_fire_department_rounded,
                          label: '$streak-day streak',
                          backgroundColor: scheme.tertiaryContainer,
                          foregroundColor: scheme.onTertiaryContainer,
                        ),
                      InfoPill(
                        icon: Icons.task_alt_rounded,
                        label: '$total check-ins',
                        backgroundColor: scheme.surfaceContainerHighest,
                        foregroundColor: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
