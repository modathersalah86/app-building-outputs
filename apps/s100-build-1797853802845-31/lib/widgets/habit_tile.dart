import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitColors(context, habit.colorIndex);
    final subtitle = streak == 0
        ? 'Ready when you are'
        : '$streak day${streak == 1 ? '' : 's'} in a row';

    return Semantics(
      button: true,
      toggled: completed,
      label: '${habit.name}. $subtitle',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: completed
              ? accent.container.withValues(alpha: 0.7)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: completed
                ? accent.onContainer.withValues(alpha: 0.18)
                : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.container,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Checkbox(
                    value: completed,
                    onChanged: (_) => onToggle(),
                    semanticLabel: completed
                        ? 'Mark ${habit.name} as not done'
                        : 'Mark ${habit.name} as done',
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
