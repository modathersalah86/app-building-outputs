import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;

  Habit copyWith({String? name, IconData? icon, Color? color}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}

const List<IconData> habitIcons = <IconData>[
  Icons.water_drop_rounded,
  Icons.directions_walk_rounded,
  Icons.menu_book_rounded,
  Icons.self_improvement_rounded,
  Icons.fitness_center_rounded,
  Icons.bedtime_rounded,
  Icons.restaurant_rounded,
  Icons.cleaning_services_rounded,
  Icons.brush_rounded,
  Icons.music_note_rounded,
  Icons.savings_rounded,
  Icons.favorite_rounded,
];

const List<Color> habitPalette = <Color>[
  Color(0xFF3F6C51),
  Color(0xFF3D6B8E),
  Color(0xFF8A5A2B),
  Color(0xFF7A4E8A),
  Color(0xFF9C4A4A),
  Color(0xFF3F7C7C),
];
