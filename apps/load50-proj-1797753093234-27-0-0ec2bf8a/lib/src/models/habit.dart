import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  final DateTime createdAt;
  final Set<DateTime> completions;
  String name;
  String emoji;
  Color color;

  static DateTime dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool isDoneOn(DateTime day) => completions.contains(dayKey(day));

  void toggle(DateTime day) {
    final DateTime key = dayKey(day);
    if (!completions.add(key)) {
      completions.remove(key);
    }
  }

  int get totalCheckIns => completions.length;

  int currentStreak(DateTime now) {
    DateTime cursor = dayKey(now);
    if (!isDoneOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    int streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
