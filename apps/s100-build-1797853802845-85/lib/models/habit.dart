import 'package:flutter/material.dart';

const List<Color> kHabitPalette = <Color>[
  Color(0xFF2E7D6B),
  Color(0xFF3F6FB5),
  Color(0xFF6B5BB5),
  Color(0xFFB25A7A),
  Color(0xFFB3564A),
  Color(0xFFB57A1E),
  Color(0xFF4F7F3F),
  Color(0xFF4A6572),
];

DateTime dayKey(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<DateTime> completions;

  bool isDoneOn(DateTime date) => completions.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completions.add(key)) {
      completions.remove(key);
    }
  }

  int get streak {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!completions.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var count = 0;
    while (completions.contains(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  int get bestStreak {
    if (completions.isEmpty) return 0;
    final sorted = completions.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final previous = sorted[i - 1];
      final expected = DateTime(previous.year, previous.month, previous.day + 1);
      if (sorted[i] == expected) {
        run++;
        if (run > best) best = run;
      } else if (sorted[i] != previous) {
        run = 1;
      }
    }
    return best;
  }

  int completionsInLastSevenDays(DateTime now) {
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (completions.contains(DateTime(now.year, now.month, now.day - i))) {
        count++;
      }
    }
    return count;
  }
}
