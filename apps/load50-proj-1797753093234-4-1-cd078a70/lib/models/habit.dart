import 'package:flutter/widgets.dart';

DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentIndex,
    required this.createdAt,
    Set<DateTime>? completedDates,
  }) : completedDates = <DateTime>{...?completedDates};

  final String id;
  final DateTime createdAt;
  final Set<DateTime> completedDates;
  String name;
  IconData icon;
  int accentIndex;

  bool isCompletedOn(DateTime day) {
    return completedDates.contains(dateOnly(day));
  }

  void setCompleted(DateTime day, bool completed) {
    final DateTime normalized = dateOnly(day);
    if (completed) {
      completedDates.add(normalized);
    } else {
      completedDates.remove(normalized);
    }
  }

  int currentStreak(DateTime today) {
    final DateTime normalizedToday = dateOnly(today);
    DateTime cursor = normalizedToday;
    if (!completedDates.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    int streak = 0;
    while (completedDates.contains(cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int completionsInLastDays(DateTime endDay, int days) {
    final DateTime end = dateOnly(endDay);
    int count = 0;
    for (int offset = 0; offset < days; offset += 1) {
      final DateTime day = DateTime(end.year, end.month, end.day - offset);
      if (completedDates.contains(day)) {
        count += 1;
      }
    }
    return count;
  }
}
