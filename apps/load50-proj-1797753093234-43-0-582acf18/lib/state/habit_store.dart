import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime? now}) {
    final base = dateOnly(now ?? DateTime.now());
    String key(int daysAgo) =>
        dateKey(base.subtract(Duration(days: daysAgo)));

    _habits.addAll([
      Habit(
        id: 'h1',
        name: 'Drink water',
        emoji: '💧',
        completedDays: {key(0), key(1), key(2), key(3)},
      ),
      Habit(
        id: 'h2',
        name: 'Read 10 pages',
        emoji: '📖',
        completedDays: {key(1), key(2), key(4)},
      ),
      Habit(
        id: 'h3',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        completedDays: {key(2), key(3), key(5)},
      ),
      Habit(
        id: 'h4',
        name: 'Tidy for 5 minutes',
        emoji: '🧹',
        completedDays: {key(1), key(3), key(6)},
      ),
    ]);
    _nextId = 5;
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  void toggleToday(Habit habit) {
    final key = dateKey(today);
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void updateHabit({
    required String id,
    required String name,
    required String emoji,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.name = trimmed;
        habit.emoji = emoji;
        notifyListeners();
        return;
      }
    }
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  int completedCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double completionRatio(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedCount(day) / _habits.length;
  }

  int streakFor(Habit habit) {
    var day = today;
    if (!habit.isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isDone(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak() {
    if (_habits.isEmpty) return 0;
    return _habits.map(streakFor).reduce(max);
  }

  int totalCheckIns() =>
      _habits.fold(0, (total, habit) => total + habit.totalCheckIns);

  List<DateTime> get lastSevenDays {
    final end = today;
    return List.generate(
      7,
      (index) => end.subtract(Duration(days: 6 - index)),
    );
  }

  int weekCheckIns() => lastSevenDays.fold(
        0,
        (total, day) => total + completedCount(day),
      );
}
