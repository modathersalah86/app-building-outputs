import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _sequence = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int get totalToday => _habits.length;

  int get doneToday => _habits.where((Habit h) => h.isDone(today)).length;

  bool get allDoneToday => _habits.isNotEmpty && doneToday == totalToday;

  double get todayProgress => totalToday == 0 ? 0 : doneToday / totalToday;

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int value = habit.streak(today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int get weeklyCheckIns {
    int total = 0;
    for (final Habit habit in _habits) {
      total += habit.completedInLast(today, 7);
    }
    return total;
  }

  int get weeklyPossible => _habits.length * 7;

  double get weeklyProgress =>
      weeklyPossible == 0 ? 0 : weeklyCheckIns / weeklyPossible;

  int doneOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDone(day)).length;

  double progressOn(DateTime day) =>
      _habits.isEmpty ? 0 : doneOn(day) / _habits.length;

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void toggleToday(Habit habit) => toggle(habit, today);

  void markAllDone() {
    if (_habits.isEmpty) {
      return;
    }
    final DateTime now = today;
    for (final Habit habit in _habits) {
      habit.markDone(now);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit_${_sequence++}',
      name: name,
      emoji: emoji,
      colorIndex: colorIndex,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habit
      ..name = name
      ..emoji = emoji
      ..colorIndex = colorIndex;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((Habit item) => item.id == habit.id);
    notifyListeners();
  }

  void refresh() => notifyListeners();

  void _seed() {
    final DateTime base = today;
    final List<_HabitSeed> seeds = <_HabitSeed>[
      _HabitSeed('Drink water', '💧', 0, <int>[0, 1, 2, 4, 5]),
      _HabitSeed('10 minute walk', '🚶', 1, <int>[1, 2, 3, 5]),
      _HabitSeed('Read 5 pages', '📖', 2, <int>[1, 3, 4, 6]),
      _HabitSeed('Evening stretch', '🧘', 5, <int>[2, 4, 6]),
    ];

    for (final _HabitSeed seed in seeds) {
      final Habit habit = Habit(
        id: 'habit_${_sequence++}',
        name: seed.name,
        emoji: seed.emoji,
        colorIndex: seed.colorIndex,
        createdAt: addDays(base, -7),
      );
      for (final int offset in seed.offsets) {
        habit.completedDays.add(dayKey(addDays(base, -offset)));
      }
      _habits.add(habit);
    }
  }
}

class _HabitSeed {
  const _HabitSeed(this.name, this.emoji, this.colorIndex, this.offsets);

  final String name;
  final String emoji;
  final int colorIndex;
  final List<int> offsets;
}
