import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayStat {
  const DayStat({required this.date, required this.done, required this.total});

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now, bool seed = true}) {
    if (seed) {
      _seed(now ?? DateTime.now());
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 4;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get completedToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isDone(today)).length;
  }

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completedDays.length);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak();
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
  }) {
    final habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, {int? index}) {
    if (habitById(habit.id) != null) {
      return;
    }
    if (index != null && index >= 0 && index <= _habits.length) {
      _habits.insert(index, habit);
    } else {
      _habits.add(habit);
    }
    notifyListeners();
  }

  void toggleToday(Habit habit) {
    habit.toggle(DateTime.now());
    notifyListeners();
  }

  List<DayStat> lastSevenDays([DateTime? now]) {
    final base = now ?? DateTime.now();
    final today = DateTime.utc(base.year, base.month, base.day);
    return List<DayStat>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      final done = _habits.where((habit) => habit.isDone(date)).length;
      return DayStat(date: date, done: done, total: _habits.length);
    });
  }

  void _seed(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);

    final breathing = Habit(
      id: 'h1',
      name: 'Box breathing',
      emoji: '🌿',
      createdAt: now.subtract(const Duration(days: 14)),
    )..completedDays.addAll(<String>[
        Habit.dayKey(today),
        Habit.dayKey(today.subtract(const Duration(days: 1))),
        Habit.dayKey(today.subtract(const Duration(days: 2))),
      ]);

    final water = Habit(
      id: 'h2',
      name: 'Drink more water',
      emoji: '💧',
      createdAt: now.subtract(const Duration(days: 20)),
    )..completedDays.addAll(<String>[
        Habit.dayKey(today.subtract(const Duration(days: 1))),
        Habit.dayKey(today.subtract(const Duration(days: 2))),
        Habit.dayKey(today.subtract(const Duration(days: 4))),
      ]);

    final walk = Habit(
      id: 'h3',
      name: 'Evening walk',
      emoji: '🚶',
      createdAt: now.subtract(const Duration(days: 9)),
    )..completedDays.addAll(<String>[
        Habit.dayKey(today.subtract(const Duration(days: 3))),
        Habit.dayKey(today.subtract(const Duration(days: 5))),
        Habit.dayKey(today.subtract(const Duration(days: 6))),
      ]);

    _habits.addAll(<Habit>[breathing, water, walk]);
  }
}
