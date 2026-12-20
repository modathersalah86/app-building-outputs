import 'package:flutter/material.dart';

@immutable
class HabitTone {
  const HabitTone(this.label, this.color);

  final String label;
  final Color color;
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitTone> habitTones = <HabitTone>[
  HabitTone('Teal', Color(0xFF00897B)),
  HabitTone('Sky', Color(0xFF1565C0)),
  HabitTone('Indigo', Color(0xFF4658C7)),
  HabitTone('Violet', Color(0xFF7442C8)),
  HabitTone('Rose', Color(0xFFC2185B)),
  HabitTone('Coral', Color(0xFFC4512D)),
  HabitTone('Amber', Color(0xFF9A6A00)),
  HabitTone('Green', Color(0xFF2E7D32)),
];

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_run_rounded, 'Movement'),
  HabitIconOption(Icons.menu_book_rounded, 'Reading'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.self_improvement_rounded, 'Mindfulness'),
  HabitIconOption(Icons.restaurant_rounded, 'Food'),
  HabitIconOption(Icons.fitness_center_rounded, 'Strength'),
  HabitIconOption(Icons.edit_note_rounded, 'Journaling'),
  HabitIconOption(Icons.local_florist_rounded, 'Outdoors'),
  HabitIconOption(Icons.savings_rounded, 'Saving'),
  HabitIconOption(Icons.brush_rounded, 'Creativity'),
  HabitIconOption(Icons.cleaning_services_rounded, 'Tidying'),
];

Color habitIconColor(Color base, Brightness brightness) {
  if (brightness == Brightness.dark) {
    return Color.lerp(base, Colors.white, 0.38)!;
  }
  return base;
}

Color habitIconBackground(Color base, Brightness brightness) {
  return base.withValues(alpha: brightness == Brightness.dark ? 0.24 : 0.14);
}
