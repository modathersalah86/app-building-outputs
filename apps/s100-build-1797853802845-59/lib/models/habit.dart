import 'package:flutter/material.dart';

import '../utils/day.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.createdAt,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  final String name;
  final IconData icon;
  final DateTime createdAt;

  /// Calendar days (local midnight) on which this habit was checked off.
  final Set<DateTime> completions;

  bool isDoneOn(DateTime date) => completions.contains(dateOnly(date));

  /// Consecutive checked days ending on [from] (or the day before when [from]
  /// itself is not checked yet).
  int currentStreak(DateTime from) {
    var cursor = dateOnly(from);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak() {
    final days = completions.map(dayNumber).toList()..sort();
    var best = 0;
    var run = 0;
    int? previous;
    for (final day in days) {
      if (previous != null && day == previous + 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  int completionsInLastSeven(DateTime today) {
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isDoneOn(addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }
}
