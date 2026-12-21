import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final DateTime _today = dateOnly(DateTime.now());
  ThemeMode _themeMode = ThemeMode.system;
  bool _haptics = true;
  int _nextId = 100;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _today;

  ThemeMode get themeMode => _themeMode;

  bool get haptics => _haptics;

  int get completedToday => _habits.where((h) => h.isDoneOn(_today)).length;

  double get todayProgress {
    if (_habits.isEmpty) return 0;
    return completedToday / _habits.length;
  }

  double get weeklyRate {
    if (_habits.isEmpty) return 0;
    final days = lastDays(7);
    final total = days.fold<double>(0, (sum, day) => sum + rateOn(day));
    return total / days.length;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      best = math.max(best, habit.currentStreak(today: _today));
    }
    return best;
  }

  int get totalChecks {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedDays.length;
    }
    return total;
  }

  int completedOn(DateTime day) {
    return _habits.where((h) => h.isDoneOn(day)).length;
  }

  double rateOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedOn(day) / _habits.length;
  }

  List<DateTime> lastDays(int count) {
    return List<DateTime>.generate(
      count,
      (index) => _today.subtract(Duration(days: count - 1 - index)),
    );
  }

  bool toggleHabit(Habit habit) {
    final done = habit.toggle(_today);
    notifyListeners();
    return done;
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void clearToday() {
    final key = dayKey(_today);
    for (final habit in _habits) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setHaptics(bool enabled) {
    if (_haptics == enabled) return;
    _haptics = enabled;
    notifyListeners();
  }

  void _seed() {
    final seeds = <(String, String, int)>[
      ('Drink water', '💧', kHabitColorValues[0]),
      ('Read 10 pages', '📖', kHabitColorValues[1]),
      ('Meditate 5 min', '🧘', kHabitColorValues[2]),
      ('Walk outside', '🚶', kHabitColorValues[3]),
      ('No screens after 10', '🌙', kHabitColorValues[4]),
    ];
    const patterns = <List<int>>[
      [1, 1, 1, 1, 1, 1, 1],
      [1, 0, 1, 1, 0, 1, 1],
      [0, 1, 1, 0, 1, 1, 1],
      [1, 1, 0, 1, 1, 0, 1],
      [0, 0, 1, 1, 1, 0, 0],
    ];

    for (var i = 0; i < seeds.length; i++) {
      final seed = seeds[i];
      final habit = Habit(
        id: 'seed-$i',
        name: seed.$1,
        emoji: seed.$2,
        colorValue: seed.$3,
      );
      final pattern = patterns[i];
      for (var daysAgo = 1; daysAgo <= 27; daysAgo++) {
        final index = (daysAgo + i * 2) % pattern.length;
        if (pattern[index] == 1) {
          habit.completedDays.add(
            dayKey(_today.subtract(Duration(days: daysAgo))),
          );
        }
      }
      if (i < 2) {
        habit.completedDays.add(dayKey(_today));
      }
      _habits.add(habit);
    }
  }
}
