import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDoneToday(habit);
    final int streak = store.streakFor(habit);
    final Color tone = habitToneColor(habit.tone, scheme);
    final Color cardColor = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.08),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    void toggle() {
      HapticFeedback.selectionClick();
      store.toggleToday(habit);
    }

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${done ? 'Complete' : 'Not complete'}. '
          '${streak == 0 ? 'No streak yet' : '$streak day streak'}.',
      onTap: toggle,
      child: ExcludeSemantics(
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: cardColor,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: done
                  ? scheme.primary.withValues(alpha: 0.32)
                  : scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: InkWell(
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: habitToneSurface(habit.tone, scheme),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(habit.icon, color: tone, size: 26),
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
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.eco_outlined,
                              size: 16,
                              color:
                                  streak > 0 ? tone : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streak > 0
                                    ? '$streak day streak'
                                    : 'Start a streak today',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: done ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            color: scheme.onPrimary,
                            size: 24,
                          )
                        : null,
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
