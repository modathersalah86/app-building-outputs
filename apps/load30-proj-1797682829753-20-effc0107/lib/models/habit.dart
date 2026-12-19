import 'package:flutter/material.dart';

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime shiftDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completedDays.remove(key)) {
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak(DateTime now) {
    var cursor = dayOnly(now);
    if (!isDoneOn(cursor)) {
      cursor = shiftDays(cursor, -1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = shiftDays(cursor, -1);
    }
    return streak;
  }

  int completionsInLastDays(DateTime now, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(shiftDays(now, -i))) {
        count += 1;
      }
    }
    return count;
  }

  int get totalCompletions => completedDays.length;
}
