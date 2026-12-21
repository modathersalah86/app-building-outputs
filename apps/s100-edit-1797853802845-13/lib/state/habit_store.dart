import 'package:flutter/material.dart';

import '../models/habit.dart';

String dateKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, List<Habit>? initialHabits})
      : _clock = clock ?? DateTime.now {
    _habits.addAll(initialHabits ?? defaultHabits);
  }

  static const List<Habit> defaultHabits = <Habit>[
    Habit(
      id: 'drink-water',
      name: 'Drink water',
      icon: Icons.water_drop_outlined,
      tone: HabitTone.teal,
    ),
    Habit(
      id: 'read-pages',
      name: 'Read 10 pages',
      icon: Icons.menu_book_outlined,
      tone: HabitTone.amber,
    ),
    Habit(
      id: 'move-body',
      name: 'Move for 10 minutes',
      icon: Icons.directions_walk_rounded,
      tone: HabitTone.indigo,
    ),
    Habit(
      id: 'evening-reset',
      name: 'Evening reset',
      icon: Icons.bedtime_outlined,
      tone: HabitTone.rose,
    ),
  ];

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today {
    final DateTime now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  String get todayKey => dateKey(today);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => isDoneToday(habit)).length;

  int get remainingToday => totalHabits - completedToday;

  bool get allDoneToday => _habits.isNotEmpty && _habits.every(isDoneToday);

  double get todayProgress =>
      totalHabits == 0 ? 0 : completedToday / totalHabits;

  int get bestActiveStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DateTime> get lastSevenDays {
    final DateTime end = today;
    return List<DateTime>.generate(7, (int index) => _shiftDay(end, index - 6));
  }

  bool isDoneToday(Habit habit) => isDoneOn(habit, today);

  bool isDoneOn(Habit habit, DateTime date) {
    return _completions[habit.id]?.contains(dateKey(date)) ?? false;
  }

  int completedOn(DateTime date) {
    return _habits.where((Habit habit) => isDoneOn(habit, date)).length;
  }

  double completionRatioOn(DateTime date) {
    return totalHabits == 0 ? 0 : completedOn(date) / totalHabits;
  }

  double get weekConsistency {
    if (totalHabits == 0) {
      return 0;
    }
    final List<DateTime> days = lastSevenDays;
    final int done = days.fold<int>(
      0,
      (int total, DateTime day) => total + completedOn(day),
    );
    return done / (totalHabits * days.length);
  }

  int streakFor(Habit habit) {
    DateTime cursor = today;
    if (!isDoneOn(habit, cursor)) {
      cursor = _shiftDay(cursor, -1);
    }

    int streak = 0;
    while (isDoneOn(habit, cursor)) {
      streak += 1;
      cursor = _shiftDay(cursor, -1);
    }
    return streak;
  }

  void toggleToday(Habit habit) {
    final Set<String> days = _completions.putIfAbsent(
      habit.id,
      () => <String>{},
    );
    final String key = todayKey;
    if (!days.add(key)) {
      days.remove(key);
    }
    notifyListeners();
  }

  int completeRemaining() {
    int completed = 0;
    final String key = todayKey;
    for (final Habit habit in _habits) {
      final Set<String> habitDays = _completions.putIfAbsent(
        habit.id,
        () => <String>{},
      );
      if (habitDays.add(key)) {
        completed += 1;
      }
    }

    if (completed > 0) {
      notifyListeners();
    }
    return completed;
  }

  void addHabit(HabitDraft draft) {
    _habits.insert(
      0,
      Habit(
        id: 'habit-${_nextId++}',
        name: draft.name.trim(),
        icon: draft.icon,
        tone: draft.tone,
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, HabitDraft draft) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: draft.name.trim(),
      icon: draft.icon,
      tone: draft.tone,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }

  static DateTime _shiftDay(DateTime day, int offset) {
    return DateTime(day.year, day.month, day.day + offset);
  }
}
