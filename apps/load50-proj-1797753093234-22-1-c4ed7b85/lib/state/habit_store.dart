import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore._(this._habits);

  factory HabitStore.seeded({DateTime? today}) {
    final reference = dateOnly(today ?? DateTime.now());
    const specs = <(String, String)>[
      ('Morning stretch', '🧘'),
      ('Read 10 pages', '📖'),
      ('Drink 8 glasses', '💧'),
      ('Evening walk', '🚶'),
    ];
    const history = <List<int>>[
      [0, 1, 2, 3, 5, 6],
      [0, 2, 3, 5, 6],
      [1, 2, 4, 6],
      [2, 4],
    ];

    final habits = <Habit>[];
    for (var index = 0; index < specs.length; index++) {
      final (name, emoji) = specs[index];
      habits.add(
        Habit(
          id: 'seed-$index',
          name: name,
          emoji: emoji,
          createdAt: reference.subtract(Duration(days: 24 - index)),
          completedDays: history[index]
              .map((offset) =>
                  dayKey(reference.subtract(Duration(days: offset))))
              .toSet(),
        ),
      );
    }
    return HabitStore._(habits);
  }

  final List<Habit> _habits;
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  Habit? findById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int completedOn(DateTime date) {
    return _habits.where((habit) => habit.isDoneOn(date)).length;
  }

  double completionRateOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  List<double> weeklyRates(DateTime end) {
    final last = dateOnly(end);
    return List<double>.generate(
      7,
      (index) => completionRateOn(last.subtract(Duration(days: 6 - index))),
    );
  }

  int perfectDays({required DateTime end, int days = 7}) {
    final last = dateOnly(end);
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (_habits.isNotEmpty &&
          completedOn(last.subtract(Duration(days: offset))) ==
              _habits.length) {
        count++;
      }
    }
    return count;
  }

  int weeklyCheckIns(DateTime end) {
    final last = dateOnly(end);
    var count = 0;
    for (final habit in _habits) {
      count += habit.completionsInRange(last);
    }
    return count;
  }

  int get bestStreak {
    var best = 0;
    final today = DateTime.now();
    for (final habit in _habits) {
      final streak = habit.streakOn(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var count = 0;
    for (final habit in _habits) {
      count += habit.completedDays.length;
    }
    return count;
  }

  bool toggle(String id, DateTime date) {
    final habit = findById(id);
    if (habit == null) return false;
    habit.toggle(date);
    notifyListeners();
    return habit.isDoneOn(date);
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, {required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(name: trimmed, emoji: emoji);
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) notifyListeners();
  }
}
