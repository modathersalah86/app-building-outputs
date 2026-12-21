import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/day.dart';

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
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;
  DateTime _selectedDate = dateOnly(DateTime.now());

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  DateTime get selectedDate => _selectedDate;

  int get totalHabits => _habits.length;

  void selectDate(DateTime date) {
    final next = dateOnly(date);
    if (isSameDay(next, _selectedDate)) {
      return;
    }
    _selectedDate = next;
    notifyListeners();
  }

  int doneCountOn(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCountOn(date) / _habits.length;
  }

  bool allDoneOn(DateTime date) =>
      _habits.isNotEmpty && doneCountOn(date) == _habits.length;

  void toggleHabit(String id, DateTime date) {
    final habit = _habitById(id);
    if (habit == null) {
      return;
    }
    final day = dateOnly(date);
    if (!habit.completions.remove(day)) {
      habit.completions.add(day);
    }
    notifyListeners();
  }

  void toggleAllOn(DateTime date) {
    if (_habits.isEmpty) {
      return;
    }
    final day = dateOnly(date);
    final allDone = allDoneOn(day);
    for (final habit in _habits) {
      if (allDone) {
        habit.completions.remove(day);
      } else {
        habit.completions.add(day);
      }
    }
    notifyListeners();
  }

  bool nameExists(String name, {String? exceptId}) {
    final needle = name.trim().toLowerCase();
    return _habits.any(
      (habit) => habit.id != exceptId && habit.name.toLowerCase() == needle,
    );
  }

  Habit addHabit({required String name, required IconData icon}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completions.length);

  int get bestCurrentStreak => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  int get bestStreakEver => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.bestStreak()),
      );

  List<DayProgress> get lastSevenDays {
    final base = today;
    return [
      for (var i = 6; i >= 0; i--)
        DayProgress(
          date: addDays(base, -i),
          done: doneCountOn(addDays(base, -i)),
          total: _habits.length,
        ),
    ];
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void _seed() {
    final base = today;
    Set<DateTime> daysAgo(List<int> offsets) =>
        {for (final offset in offsets) addDays(base, -offset)};

    _habits.addAll([
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        createdAt: addDays(base, -28),
        completions: daysAgo([1, 2, 3, 4, 5, 6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        createdAt: addDays(base, -21),
        completions: daysAgo([0, 1, 3, 5]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Morning walk',
        icon: Icons.directions_walk,
        createdAt: addDays(base, -14),
        completions: daysAgo([1, 2, 4, 6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Meditate',
        icon: Icons.self_improvement,
        createdAt: addDays(base, -10),
        completions: daysAgo([0, 3, 6]),
      ),
    ]);
  }
}
