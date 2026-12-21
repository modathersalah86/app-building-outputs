import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory source of truth for the whole app.
///
/// Habits and their completion history live here and every mutation calls
/// [notifyListeners] so the UI can rebuild deterministically.
class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get doneTodayCount => _habits.where((h) => h.doneToday).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneTodayCount / _habits.length;

  int get bestStreak {
    final now = DateTime.now();
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(now);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get weekCompletions {
    final now = DateTime.now();
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInLastDays(now, 7);
    }
    return total;
  }

  String _newId() {
    _idCounter++;
    return 'h${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  void toggleToday(String id) {
    final habit = _habitById(id);
    if (habit == null) return;
    habit.setDone(DateTime.now(), !habit.doneToday);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: _newId(),
        name: trimmed,
        emoji: emoji,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((h) => h.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime daysAgo(int n) => today.subtract(Duration(days: n));

    final water = Habit(
      id: _newId(),
      name: 'Drink water',
      emoji: '💧',
      createdAt: daysAgo(20),
    );
    for (final offset in const [1, 2, 3, 4]) {
      water.setDone(daysAgo(offset), true);
    }

    final read = Habit(
      id: _newId(),
      name: 'Read 10 pages',
      emoji: '📖',
      createdAt: daysAgo(18),
    );
    for (final offset in const [0, 1, 2, 5]) {
      read.setDone(daysAgo(offset), true);
    }

    final move = Habit(
      id: _newId(),
      name: 'Move your body',
      emoji: '🏃',
      createdAt: daysAgo(14),
    );
    for (final offset in const [0, 2, 4, 6]) {
      move.setDone(daysAgo(offset), true);
    }

    final meditate = Habit(
      id: _newId(),
      name: 'Meditate',
      emoji: '🧘',
      createdAt: daysAgo(10),
    );
    for (final offset in const [1, 3, 5]) {
      meditate.setDone(daysAgo(offset), true);
    }

    _habits.addAll(<Habit>[water, read, move, meditate]);
  }
}
