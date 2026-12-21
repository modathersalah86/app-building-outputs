import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? referenceDate})
      : _today = Habit.startOfDay(referenceDate ?? DateTime.now()) {
    _seed();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => _today;
  List<Habit> get habits => List.unmodifiable(_habits);
  int get totalHabits => _habits.length;
  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;
  bool get isEmpty => _habits.isEmpty;
  bool get allDoneToday =>
      totalHabits > 0 && completedToday == totalHabits;
  double get todayProgress =>
      totalHabits == 0 ? 0 : completedToday / totalHabits;

  int get bestStreak => _habits.fold<int>(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  int get completionsThisWeek => lastSevenDays.fold<int>(
        0,
        (total, day) => total + day.done,
      );

  List<DayProgress> get lastSevenDays {
    return List<DayProgress>.generate(7, (index) {
      final date = DateTime(
        today.year,
        today.month,
        today.day - (6 - index),
      );
      final done = _habits
          .where((habit) => habit.isCompletedOn(date))
          .length;
      return DayProgress(date: date, done: done, total: totalHabits);
    });
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(id: 'habit-${_nextId++}', name: trimmed, emoji: emoji),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final removed = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != removed) {
      notifyListeners();
    }
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(today);
        notifyListeners();
        return;
      }
    }
  }

  void completeAllToday() {
    var changed = false;
    for (final habit in _habits) {
      if (!habit.isCompletedOn(today)) {
        habit.toggle(today);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void _seed() {
    Habit build(
      String id,
      String name,
      String emoji,
      List<int> completedDaysAgo,
      bool doneToday,
    ) {
      final habit = Habit(id: id, name: name, emoji: emoji);
      for (final daysAgo in completedDaysAgo) {
        habit.completedDays.add(
          Habit.dayKey(DateTime(today.year, today.month, today.day - daysAgo)),
        );
      }
      if (doneToday) {
        habit.completedDays.add(Habit.dayKey(today));
      }
      return habit;
    }

    _habits.addAll(<Habit>[
      build('water', 'Drink 8 glasses of water', '💧',
          <int>[1, 2, 3, 5, 6, 7, 8, 9, 10], true),
      build('walk', 'Take a 20 minute walk', '🚶', <int>[1, 2, 4, 5, 6, 8],
          false),
      build('read', 'Read 10 pages', '📖',
          <int>[1, 2, 3, 4, 6, 7, 8, 9, 10, 11], true),
      build('meditate', 'Meditate for 5 minutes', '🧘', <int>[2, 3, 4, 6],
          false),
      build('sleep', 'Screen off before bed', '🌙', <int>[1, 2, 3, 4, 5, 6],
          false),
    ]);
  }
}
