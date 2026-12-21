import 'package:flutter/material.dart';

enum HabitTone { teal, amber, rose, indigo }

extension HabitToneDetails on HabitTone {
  String get label => switch (this) {
        HabitTone.teal => 'Teal',
        HabitTone.amber => 'Amber',
        HabitTone.rose => 'Rose',
        HabitTone.indigo => 'Indigo',
      };
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
  });

  final String id;
  final String name;
  final IconData icon;
  final HabitTone tone;

  Habit copyWith({String? name, IconData? icon, HabitTone? tone}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      tone: tone ?? this.tone,
    );
  }
}

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.tone,
  });

  final String name;
  final IconData icon;
  final HabitTone tone;
}

class HabitIcons {
  const HabitIcons._();

  static const List<IconData> choices = <IconData>[
    Icons.water_drop_outlined,
    Icons.menu_book_outlined,
    Icons.directions_walk_rounded,
    Icons.self_improvement_rounded,
    Icons.bedtime_outlined,
    Icons.restaurant_rounded,
    Icons.brush_outlined,
    Icons.music_note_rounded,
    Icons.fitness_center_rounded,
    Icons.eco_outlined,
  ];
}
