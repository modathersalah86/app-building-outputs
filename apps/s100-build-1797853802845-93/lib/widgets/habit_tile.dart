import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'emoji_avatar.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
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
    final bool isDark = theme.brightness == Brightness.dark;
    final Color success = AppColors.success(theme.brightness);
    final String subtitle = done
        ? 'Checked off today · $streak-day streak'
        : (streak > 0 ? '$streak-day streak' : 'Ready when you are');

    return Card(
      clipBehavior: Clip.antiAlias,
      color: done
          ? AppColors.successContainer(theme.brightness)
              .withValues(alpha: isDark ? 0.55 : 0.75)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: done
            ? BorderSide(color: success.withValues(alpha: 0.45))
            : BorderSide.none,
      ),
      child: CheckboxListTile(
        value: done,
        onChanged: (_) => onToggle(),
        secondary: EmojiAvatar(
          emoji: habit.emoji,
          colorIndex: habit.colorIndex,
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
        ),
        activeColor: success,
        checkColor: isDark ? const Color(0xFF10241A) : Colors.white,
        side: BorderSide(
          color: done ? success : scheme.outline,
          width: 1.6,
        ),
        checkboxSemanticLabel:
            done ? 'Mark ${habit.name} not done' : 'Mark ${habit.name} done',
        enableFeedback: true,
      ),
    );
  }
}
