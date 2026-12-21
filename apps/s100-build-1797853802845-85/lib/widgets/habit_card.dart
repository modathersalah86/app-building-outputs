import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.store,
    this.trailing,
    this.showCheck = true,
  });

  final Habit habit;
  final HabitStore store;
  final Widget? trailing;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final done = habit.isDoneOn(now);
    final streak = habit.streak;
    final week = habit.completionsInLastSevenDays(now);
    final streakLabel = streak == 0 ? 'No streak' : '$streak day streak';
    final tint = Color.alphaBlend(
      habit.color.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.32 : 0.16,
      ),
      scheme.surfaceContainerLow,
    );

    void handleToggle() {
      HapticFeedback.selectionClick();
      store.toggle(habit);
    }

    return Card(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        onTap: handleToggle,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${done ? 'Done today' : 'Not done today'} · $streakLabel · $week of 7 days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (showCheck) ...[
                const SizedBox(width: 6),
                _CheckButton(
                  done: done,
                  name: habit.name,
                  onPressed: handleToggle,
                ),
              ] else if (trailing != null) ...[
                const SizedBox(width: 4),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.done,
    required this.name,
    required this.onPressed,
  });

  final bool done;
  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      isSelected: done,
      tooltip: done ? 'Mark $name as not done' : 'Mark $name as done',
      icon: const Icon(Icons.circle_outlined),
      selectedIcon: const Icon(Icons.check_circle_rounded),
      iconSize: 28,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(CircleBorder()),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return Colors.transparent;
        }),
        overlayColor: WidgetStatePropertyAll<Color>(
          scheme.primary.withValues(alpha: 0.08),
        ),
      ),
    );
  }
}
