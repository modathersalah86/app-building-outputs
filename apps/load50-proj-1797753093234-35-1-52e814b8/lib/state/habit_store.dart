import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seedStarterHabits();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday => completedOn(today);

  int get remainingToday => _habits.length - completedToday;

  double get progressToday =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int completedOn(DateTime day) {
    final key = dateKey(day);
    return _habits.where((habit) => habit.completions.contains(key)).length;
  }

  bool isCompleted(Habit habit, DateTime day) =>
      habit.completions.contains(dateKey(day));

  void toggle(Habit habit, [DateTime? day]) {
    final key = dateKey(day ?? today);
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  void markAllComplete() {
    final key = dateKey(today);
    for (final habit in _habits) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: _nextId++,
      name: name.trim(),
      emoji: emoji,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  ({Habit habit, int index}) removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex =
        index < 0 ? 0 : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int streakFor(Habit habit) => habit.streakOn(today);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.streakOn(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  void _seedStarterHabits() {
    final now = today;

    final water = Habit(
      id: _nextId++,
      name: 'Drink water',
      emoji: '💧',
      createdAt: addDays(now, -30),
    );
    for (var i = 0; i < 7; i++) {
      water.completions.add(dateKey(addDays(now, -i)));
    }

    final read = Habit(
      id: _nextId++,
      name: 'Read 10 pages',
      emoji: '📖',
      createdAt: addDays(now, -14),
    );
    for (var i = 1; i <= 3; i++) {
      read.completions.add(dateKey(addDays(now, -i)));
    }

    final walk = Habit(
      id: _nextId++,
      name: 'Evening walk',
      emoji: '🚶',
      createdAt: addDays(now, -9),
    );
    for (final day in <int>[1, 3, 5]) {
      walk.completions.add(dateKey(addDays(now, -day)));
    }

    _habits.addAll(<Habit>[water, read, walk]);
  }
}
