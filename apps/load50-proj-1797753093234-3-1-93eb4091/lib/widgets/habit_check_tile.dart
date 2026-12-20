import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    final accentContainer = habitAccentContainer(context, habit.colorIndex);
    final accentOnContainer =
        habitAccentOnContainer(context, habit.colorIndex);

    final cuePart = habit.cue.isEmpty ? '' : ' ${habit.cue}.';
    final semanticsLabel =
        '${habit.name}.$cuePart ${completed ? 'Done' : 'Not done'}.';

    return Semantics(
      container: true,
      button: true,
      enabled: true,
      checked: completed,
      label: semanticsLabel,
      onTap: onToggle,
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: completed
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: accentContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 26,
                        height: 1.0,
                        color: accentOnContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: completed
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                        if (habit.cue.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            habit.cue,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: completed ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: completed ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey('done'),
                              size: 24,
                              color: scheme.onPrimary,
                            )
                          : const SizedBox.shrink(key: ValueKey('open')),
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
