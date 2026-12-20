import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final DateTime now = DateTime.now();
    final DateTime today = Habit.dayKey(now);
    DateTime day(int daysAgo) =>
        DateTime(today.year, today.month, today.day - daysAgo);

    Habit build(
      String id,
      String name,
      String emoji,
      Color color,
      List<int> doneDaysAgo,
    ) {
      return Habit(
        id: id,
        name: name,
        emoji: emoji,
        color: color,
        createdAt: day(9),
        completions: <DateTime>{
          for (final int offset in doneDaysAgo) day(offset),
        },
      );
    }

    return HabitStore(
      habits: <Habit>[
        build('seed-water', 'Drink water', '💧', habitPalette[0], <int>[
          0,
          1,
          2,
          3,
          4,
          5,
        ]),
        build('seed-read', 'Read 20 pages', '📚', habitPalette[2], <int>[
          0,
          1,
          3,
          5,
        ]),
        build('seed-move', 'Move for 30 min', '🏃', habitPalette[3], <int>[
          1,
          2,
          4,
          6,
        ]),
        build('seed-meditate', 'Meditate', '🧘', habitPalette[1], <int>[
          2,
          4,
          6,
        ]),
      ],
    );
  }

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => Habit.dayKey(DateTime.now());

  int get doneToday =>
      _habits.where((Habit habit) => habit.isDoneOn(today)).length;

  int get remainingToday => _habits.length - doneToday;

  bool get allDoneToday => _habits.isNotEmpty && remainingToday == 0;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(DateTime.now());
      if (streak > best) best = streak;
    }
    return best;
  }

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void completeAllToday() {
    bool changed = false;
    for (final Habit habit in _habits) {
      if (!habit.isDoneOn(today)) {
        habit.completions.add(today);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name;
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((Habit item) => item.id == habit.id);
    notifyListeners();
  }

  void restoreHabit(Habit habit) {
    if (_habits.every((Habit item) => item.id != habit.id)) {
      _habits.add(habit);
      notifyListeners();
    }
  }

  List<DateTime> lastDays(int count, {DateTime? now}) {
    final DateTime base = Habit.dayKey(now ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (int index) => DateTime(
        base.year,
        base.month,
        base.day - (count - 1 - index),
      ),
    );
  }

  List<Habit> _activeOn(DateTime day) {
    final DateTime key = Habit.dayKey(day);
    return _habits
        .where((Habit habit) => !Habit.dayKey(habit.createdAt).isAfter(key))
        .toList();
  }

  double completionForDay(DateTime day) {
    final List<Habit> active = _activeOn(day);
    if (active.isEmpty) return 0;
    final int done =
        active.where((Habit habit) => habit.isDoneOn(day)).length;
    return done / active.length;
  }

  int checkInsForDay(DateTime day) =>
      _habits.where((Habit habit) => habit.isDoneOn(day)).length;

  double weekCompletionRate({int days = 7}) {
    int done = 0;
    int opportunities = 0;
    for (final DateTime day in lastDays(days)) {
      final List<Habit> active = _activeOn(day);
      opportunities += active.length;
      done += active.where((Habit habit) => habit.isDoneOn(day)).length;
    }
    if (opportunities == 0) return 0;
    return done / opportunities;
  }

  int weekCheckIns({int days = 7}) {
    int done = 0;
    for (final DateTime day in lastDays(days)) {
      done += checkInsForDay(day);
    }
    return done;
  }
}
