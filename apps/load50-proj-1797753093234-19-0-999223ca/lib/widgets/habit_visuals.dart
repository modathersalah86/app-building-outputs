import 'package:flutter/material.dart';

import '../theme/habit_palette.dart';

class HabitIconTile extends StatelessWidget {
  const HabitIconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 46,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: habitIconBackground(color, brightness),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon,
        color: habitIconColor(color, brightness),
        size: size * 0.52,
      ),
    );
  }
}
