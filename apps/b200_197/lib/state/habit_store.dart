import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;

  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today, bool seed = true})
      : _today = dateOnly(today ?? DateTime.now()) {
    if (seed) {
      _habits.addAll(_sampleHabits(_today));
    }
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _today;
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => _today;

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(_today);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DaySummary> weekSummary() {
    return List<DaySummary>.generate(7, (index) {
      final date = DateTime(_today.year, _today.month, _today.day - (6 - index));
      return DaySummary(
        date: date,
        completed:
            _habits.where((habit) => habit.isCompletedOn(date)).length,
        total: _habits.length,
      );
    });
  }

  void refreshToday() {
    final now = dateOnly(DateTime.now());
    if (now != _today) {
      _today = now;
      notifyListeners();
    }
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void toggleHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].toggledOn(_today);
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void resetDemo() {
    _habits
      ..clear()
      ..addAll(_sampleHabits(_today));
    _nextId = 0;
    notifyListeners();
  }

  void clearAll() {
    _habits.clear();
    notifyListeners();
  }

  static List<Habit> _sampleHabits(DateTime today) {
    DateTime daysAgo(int days) =>
        DateTime(today.year, today.month, today.day - days);

    return <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: {daysAgo(1), daysAgo(2), daysAgo(3), daysAgo(4)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        completedDates: {daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: 'seed-move',
        name: 'Move your body for 30 minutes',
        emoji: '🏃',
        completedDates: {daysAgo(2), daysAgo(3)},
      ),
      Habit(
        id: 'seed-meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
      ),
    ];
  }
}
