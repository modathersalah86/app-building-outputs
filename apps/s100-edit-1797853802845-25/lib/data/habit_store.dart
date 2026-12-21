import 'package:flutter/foundation.dart';

import '../models/date_utils.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int _nextId = 1;

  void _seed() {
    final now = DateTime.now();
    final today = dayOnly(now);
    _habits.addAll([
      Habit(
        id: 'h${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        paletteIndex: 0,
        createdAt: today.subtract(const Duration(days: 12)),
        completed: _history(today, 6),
      ),
      Habit(
        id: 'h${_nextId++}',
        name: 'Morning walk',
        emoji: '🚶',
        paletteIndex: 1,
        createdAt: today.subtract(const Duration(days: 9)),
        completed: _history(today, 3),
      ),
      Habit(
        id: 'h${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📖',
        paletteIndex: 2,
        createdAt: today.subtract(const Duration(days: 5)),
        completed: _history(today, 1),
      ),
    ]);
  }

  Set<String> _history(DateTime today, int lastN) {
    final keys = <String>{};
    for (var i = 1; i <= lastN; i++) {
      keys.add(dateKey(today.subtract(Duration(days: i))));
    }
    return keys;
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      paletteIndex: _habits.length % 4,
      createdAt: dayOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((h) => h.id == habit.id);
    notifyListeners();
  }

  int doneCount(DateTime day) => _habits.where((h) => h.isDone(day)).length;

  double progress(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  bool get allDone =>
      _habits.isNotEmpty && doneCount(DateTime.now()) == _habits.length;

  int bestStreak() {
    if (_habits.isEmpty) return 0;
    return _habits
        .map((h) => h.currentStreak(DateTime.now()))
        .reduce((a, b) => a > b ? a : b);
  }

  int totalCheckins(int days) {
    final today = dayOnly(DateTime.now());
    final start = today.subtract(Duration(days: days - 1));
    return _habits.fold<int>(
      0,
      (sum, h) => sum + h.completedInRange(start, today),
    );
  }
}
