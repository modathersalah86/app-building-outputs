import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;

  String _status(bool done, int streak) {
    if (done) {
      return streak > 1 ? '$streak day streak' : 'Done for the day';
    }
    if (streak > 0) {
      return streak == 1
          ? '1 day streak waiting'
          : '$streak day streak waiting';
    }
    return 'Not checked yet';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final done = habit.isDoneOn(date);
    final status = _status(done, habit.streakOn(date));

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $status',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color:
                done ? semantic.successContainer : colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: done
                  ? semantic.success.withValues(alpha: 0.28)
                  : colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: done
                            ? colors.surface.withValues(alpha: 0.72)
                            : colors.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        habit.emoji,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 24, height: 1),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: done
                                  ? semantic.onSuccessContainer
                                  : colors.onSurface,
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                              decorationColor: semantic.onSuccessContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            status,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: done
                                  ? semantic.onSuccessContainer.withValues(
                                      alpha: 0.82,
                                    )
                                  : colors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: done ? semantic.success : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done
                              ? semantic.success
                              : colors.outline.withValues(alpha: 0.65),
                          width: 1.8,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          done
                              ? Icons.check_rounded
                              : Icons.radio_button_unchecked_rounded,
                          key: ValueKey<bool>(done),
                          size: 22,
                          color: done ? semantic.onSuccess : colors.outline,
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
