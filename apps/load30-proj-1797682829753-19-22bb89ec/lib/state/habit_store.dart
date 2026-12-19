import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seedDemoData();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  DateTime get today => dateOnly(_clock());

  int get completedToday =>
      _habits.where((Habit habit) => habit.isDoneOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get currentBestStreak {
    var best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, habit.streakFor(today));
    }
    return best;
  }

  double get monthlyCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    final DateTime start = today.subtract(const Duration(days: 29));
    var done = 0;
    for (var i = 0; i < 30; i++) {
      final DateTime day = start.add(Duration(days: i));
      done += completionsOn(day);
    }
    return done / (_habits.length * 30);
  }

  int get weeklyCompletions {
    var done = 0;
    for (final DateTime day in lastSevenDays) {
      done += completionsOn(day);
    }
    return done;
  }

  List<DateTime> get lastSevenDays {
    final DateTime end = today;
    return List<DateTime>.generate(
      7,
      (int index) => end.subtract(Duration(days: 6 - index)),
    );
  }

  int completionsOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDoneOn(day)).length;

  void toggleToday(String habitId) {
    final Habit? habit = _habitById(habitId);
    if (habit == null) {
      return;
    }
    habit.toggle(today);
    notifyListeners();
  }

  void markAllDoneToday() {
    if (_habits.isEmpty) {
      return;
    }
    for (final Habit habit in _habits) {
      if (!habit.isDoneOn(today)) {
        habit.toggle(today);
      }
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        colorIndex: colorIndex,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((Habit habit) => habit.id == habitId);
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void _seedDemoData() {
    final DateTime anchor = today;

    DateTime daysAgo(int days) => anchor.subtract(Duration(days: days));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        colorIndex: 4,
        completions: <String>{
          for (final int offset in <int>[0, 1, 2, 3]) dateKey(daysAgo(offset)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📚',
        colorIndex: 1,
        completions: <String>{
          for (final int offset in <int>[1, 2, 4]) dateKey(daysAgo(offset)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        colorIndex: 2,
        completions: <String>{
          for (final int offset in <int>[0, 1, 5, 6]) dateKey(daysAgo(offset)),
        },
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Tidy up',
        emoji: '🧹',
        colorIndex: 6,
        completions: <String>{
          for (final int offset in <int>[2, 5]) dateKey(daysAgo(offset)),
        },
      ),
    ]);
  }
}
