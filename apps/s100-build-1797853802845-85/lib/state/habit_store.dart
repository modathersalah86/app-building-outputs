import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    _createdAt = DateTime.now();
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  late final DateTime _createdAt;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int completedOn(DateTime day) {
    final key = dayKey(day);
    return _habits.where((habit) => habit.completions.contains(key)).length;
  }

  int get completedToday => completedOn(DateTime.now());

  bool get allDoneToday => _habits.isNotEmpty && completedToday == _habits.length;

  double get todayProgress => _habits.isEmpty ? 0 : completedToday / _habits.length;

  double completionOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedOn(day) / _habits.length;
  }

  List<DateTime> get lastSevenDays {
    final now = DateTime.now();
    return List<DateTime>.generate(
      7,
      (index) => DateTime(now.year, now.month, now.day - (6 - index)),
    );
  }

  double get weeklyAverage {
    if (_habits.isEmpty) return 0;
    final days = lastSevenDays;
    var sum = 0.0;
    for (final day in days) {
      sum += completionOn(day);
    }
    return sum / days.length;
  }

  int get checkInsThisWeek {
    var sum = 0;
    for (final day in lastSevenDays) {
      sum += completedOn(day);
    }
    return sum;
  }

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completions.length);

  int get bestStreak =>
      _habits.fold(0, (best, habit) => habit.bestStreak > best ? habit.bestStreak : best);

  List<Habit> get habitsByStreak {
    final sorted = List<Habit>.from(_habits);
    sorted.sort((a, b) {
      final byStreak = b.streak.compareTo(a.streak);
      if (byStreak != 0) return byStreak;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }

  void toggle(Habit habit, {DateTime? on}) {
    habit.toggle(on ?? DateTime.now());
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${_createdAt.microsecondsSinceEpoch}-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    var target = index;
    if (target < 0) target = 0;
    if (target > _habits.length) target = _habits.length;
    _habits.insert(target, habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);

    _habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: kHabitPalette[1],
        completions: {day(0), day(-1), day(-2), day(-3), day(-5)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        color: kHabitPalette[5],
        completions: {day(0), day(-1), day(-2)},
      ),
      Habit(
        id: 'seed-walk',
        name: 'Take a 15 minute walk',
        emoji: '🚶',
        color: kHabitPalette[0],
        completions: {day(-1), day(-3)},
      ),
    ]);
  }
}
