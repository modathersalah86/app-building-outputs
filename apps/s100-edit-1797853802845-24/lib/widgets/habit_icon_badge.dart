import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({super.key, required this.habit, this.size = 44});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color accent = accentOn(context, habit.color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(habit.icon, size: size * 0.5, color: accent),
    );
  }
}
