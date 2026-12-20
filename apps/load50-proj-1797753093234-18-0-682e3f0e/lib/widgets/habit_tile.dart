import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
  });

  final Habit habit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic =
        theme.extension<AppSemanticColors>() ?? AppSemanticColors.light;
    final DateTime today = DateTime.now();
    final bool done = habit.isCompletedOn(today);
    final int streak = habit.currentStreak(today);

    final String subtitle;
    if (done && streak > 1) {
      subtitle = 'Done today · $streak day streak';
    } else if (done) {
      subtitle = 'Done today';
    } else if (streak > 0) {
      subtitle = '$streak day streak · keep it going';
    } else {
      subtitle = 'Not checked in yet';
    }

    final Color foreground =
        done ? semantic.onSuccessContainer : scheme.onSurface;
    final Color mutedForeground =
        done ? semantic.onSuccessContainer : scheme.onSurfaceVariant;

    return Card(
      color: done ? semantic.successContainer : scheme.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.selectionClick();
          onToggle();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? scheme.surface : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Checkbox(
                value: done,
                onChanged: (_) {
                  HapticFeedback.selectionClick();
                  onToggle();
                },
                shape: const CircleBorder(),
                side: BorderSide(color: scheme.outline),
                activeColor: semantic.success,
                checkColor: semantic.onSuccess,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                semanticLabel: done
                    ? 'Mark ${habit.name} as not done'
                    : 'Mark ${habit.name} as done',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
