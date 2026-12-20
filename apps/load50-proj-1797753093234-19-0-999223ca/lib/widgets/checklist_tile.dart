import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'habit_visuals.dart';

class ChecklistTile extends StatelessWidget {
  const ChecklistTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    final String semanticLabel = (StringBuffer()
          ..write(habit.name)
          ..write(done ? '. Completed.' : '. Not completed.')
          ..write(habit.cue.isEmpty ? '' : ' ${habit.cue}.'))
        .toString();

    final TextStyle? titleStyle = text.titleMedium?.copyWith(
      fontWeight: done ? FontWeight.w500 : FontWeight.w700,
      color: done ? colors.onSurfaceVariant : colors.onSurface,
      decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
      decorationColor: colors.onSurfaceVariant,
      decorationThickness: 1.4,
      height: 1.3,
    );

    return Semantics(
      container: true,
      button: true,
      checked: done,
      label: semanticLabel,
      onTap: onToggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: done ? colors.surfaceContainer : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: done
                ? colors.primary.withValues(alpha: 0.3)
                : colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: <Widget>[
                    HabitIconTile(
                      icon: habit.icon,
                      color: habit.color,
                      size: 46,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(habit.name, style: titleStyle),
                          if (habit.cue.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 3),
                            Text(
                              habit.cue,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        key: ValueKey<bool>(done),
                        size: 32,
                        color: done ? colors.primary : colors.outline,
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
