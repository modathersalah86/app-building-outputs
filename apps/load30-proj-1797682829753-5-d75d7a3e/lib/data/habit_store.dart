import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String get todayKey => Habit.dayKey(today);

  bool isDoneToday(Habit habit) => habit.completedDays.contains(todayKey);

  int get completedToday => _habits.where(isDoneToday).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int completedOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isCompletedOn(day)).length;

  double completionOn(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  List<DateTime> get recentDays => List<DateTime>.generate(
        7,
        (int index) => today.subtract(Duration(days: 6 - index)),
      );

  int get weeklyCheckIns =>
      recentDays.fold(0, (int sum, DateTime day) => sum + completedOn(day));

  int get weeklyPossible => _habits.length * 7;

  double get weeklyRatio =>
      weeklyPossible == 0 ? 0 : weeklyCheckIns / weeklyPossible;

  int currentStreak(Habit habit) {
    DateTime day = today;
    if (!habit.isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (habit.isCompletedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDays.isEmpty) {
      return 0;
    }
    final List<DateTime> days = habit.completedDays
        .map(Habit.parseDayKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    int best = 1;
    int run = 1;
    for (int i = 1; i < days.length; i++) {
      final int gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
      } else if (gap > 1) {
        run = 1;
      }
      best = math.max(best, run);
    }
    return best;
  }

  void toggleToday(Habit habit) {
    if (habit.completedDays.contains(todayKey)) {
      habit.completedDays.remove(todayKey);
    } else {
      habit.completedDays.add(todayKey);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final Habit habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, {int? index}) {
    if (_habits.contains(habit)) {
      return;
    }
    final int at =
        index == null ? _habits.length : index.clamp(0, _habits.length);
    _habits.insert(at, habit);
    notifyListeners();
  }

  void clearAll() {
    _habits.clear();
    notifyListeners();
  }

  void resetToSample() {
    _habits.clear();
    _seed();
    notifyListeners();
  }

  void _seed() {
    final DateTime base = today;
    final List<(String, String, Color, List<int>)> samples =
        <(String, String, Color, List<int>)>[
      (
        'Read 10 pages',
        '📚',
        const Color(0xFF3F7D5B),
        <int>[-1, -2, -3, -5],
      ),
      (
        'Drink water',
        '💧',
        const Color(0xFF2F6DA8),
        <int>[-1, -2, -4, -6],
      ),
      (
        'Move 20 minutes',
        '🏃',
        const Color(0xFFB15C2E),
        <int>[-2, -3, -5],
      ),
    ];

    for (final (String name, String emoji, Color color, List<int> offsets)
        in samples) {
      final Habit habit = Habit(
        id: 'sample-${_idCounter++}',
        name: name,
        emoji: emoji,
        color: color,
      );
      for (final int offset in offsets) {
        habit.completedDays.add(
          Habit.dayKey(base.add(Duration(days: offset))),
        );
      }
      _habits.add(habit);
    }
  }
}
