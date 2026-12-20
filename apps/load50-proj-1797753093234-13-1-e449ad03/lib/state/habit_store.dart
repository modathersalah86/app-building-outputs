import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

String dayKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime daysAgo(int days) {
    final DateTime base = today;
    return DateTime(base.year, base.month, base.day - days);
  }

  List<DateTime> get lastSevenDays {
    return <DateTime>[for (int i = 6; i >= 0; i--) daysAgo(i)];
  }

  bool isDone(Habit habit, DateTime date) {
    return habit.completedDates.contains(dayKey(date));
  }

  int doneCount(DateTime date) {
    return _habits.where((Habit habit) => isDone(habit, date)).length;
  }

  double completionFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(date) / _habits.length;
  }

  int doneInLastSevenDays(Habit habit) {
    int count = 0;
    for (int i = 0; i < 7; i++) {
      if (isDone(habit, daysAgo(i))) {
        count++;
      }
    }
    return count;
  }

  int currentStreak(Habit habit) {
    DateTime cursor = today;
    if (!isDone(habit, cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    int streak = 0;
    while (isDone(habit, cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int bestCurrentStreak() {
    int best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, currentStreak(habit));
    }
    return best;
  }

  int get totalCheckIns {
    int total = 0;
    for (final Habit habit in _habits) {
      total += habit.completedDates.length;
    }
    return total;
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  void toggle(Habit habit, DateTime date) {
    if (!_habits.contains(habit)) {
      return;
    }
    final String key = dayKey(date);
    if (!habit.completedDates.add(key)) {
      habit.completedDates.remove(key);
    }
    notifyListeners();
  }

  Habit add({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      colorValue: colorValue,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void update(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    habit
      ..name = name
      ..emoji = emoji
      ..colorValue = colorValue;
    notifyListeners();
  }

  void remove(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void insertAt(int index, Habit habit) {
    final int safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    _seedHabit('Drink water', '💧', 0, <int>[0, 1, 2, 3, 5]);
    _seedHabit('Read 10 pages', '📚', 1, <int>[1, 2, 4, 6]);
    _seedHabit('Move your body', '🏃', 2, <int>[0, 2, 3]);
    _seedHabit('Practice gratitude', '🌿', 3, <int>[0, 1, 4]);
  }

  void _seedHabit(String name, String emoji, int colorIndex, List<int> days) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      colorValue: habitPalette[colorIndex % habitPalette.length],
      createdAt: daysAgo(7),
    );
    for (final int day in days) {
      habit.completedDates.add(dayKey(daysAgo(day)));
    }
    _habits.add(habit);
  }
}
