import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory source of truth for habits and daily completions.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 100;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;

  DateTime get today => dateOnly(DateTime.now());

  List<DateTime> get weekDays => List<DateTime>.generate(
      7, (index) => today.subtract(Duration(days: 6 - index)));

  void _seed() {
    final seeds = <List<String>>[
      <String>['Drink water', '💧'],
      <String>['Read 10 pages', '📖'],
      <String>['Walk 20 minutes', '🚶'],
      <String>['Stretch', '🧘'],
    ];
    final now = today;
    for (var index = 0; index < seeds.length; index++) {
      final habit = Habit(
        id: 'seed-$index',
        name: seeds[index][0],
        emoji: seeds[index][1],
        colorIndex: index,
      );
      for (var back = 0; back < 14; back++) {
        final day = now.subtract(Duration(days: back));
        final done = back == 0 ? index < 2 : (back + index) % 4 != 0;
        if (done) {
          habit.completedDays.add(dayKey(day));
        }
      }
      _habits.add(habit);
    }
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: _habits.length % 4,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime day) {
    final next = !habit.isDone(day);
    habit.setDone(day, next);
    notifyListeners();
  }

  /// Marks every unfinished habit done for [day]. Returns how many changed.
  int completeAll(DateTime day) {
    var changed = 0;
    for (final habit in _habits) {
      if (!habit.isDone(day)) {
        habit.setDone(day, true);
        changed++;
      }
    }
    if (changed > 0) {
      notifyListeners();
    }
    return changed;
  }

  int completedCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double progressFor(DateTime day) =>
      _habits.isEmpty ? 0 : completedCount(day) / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedCount(today) == _habits.length;

  int weekCountFor(Habit habit) =>
      weekDays.where((day) => habit.isDone(day)).length;

  int get weekTotal =>
      _habits.fold(0, (sum, habit) => sum + weekCountFor(habit));

  int get weekPossible => _habits.length * 7;

  int streakFor(Habit habit) {
    var cursor = today;
    if (!habit.isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }
}
