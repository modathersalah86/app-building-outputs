import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitBadge extends StatelessWidget {
  const HabitBadge({super.key, required this.habit, this.size = 48});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final HabitAccentColors accent = habitAccentOf(context, habit.accentIndex);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.color.withValues(alpha: isDark ? 0.24 : 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Icon(habit.icon, color: accent.color, size: size * 0.52),
    );
  }
}
