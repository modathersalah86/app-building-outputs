import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    DateTime? createdAt,
    Set<DateTime>? completions,
  })  : createdAt = createdAt ?? DateTime.now(),
        completions = completions ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<DateTime> completions;
}
