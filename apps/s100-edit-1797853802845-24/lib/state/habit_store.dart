import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String dateKey(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Set<String> _completionsFor(String habitId) {
    return _completions.putIfAbsent(habitId, () => <String>{});
  }

  bool isCompleted(String habitId, DateTime date) {
    return _completions[habitId]?.contains(dateKey(date)) ?? false;
  }

  bool isCompletedToday(String habitId) {
    return isCompleted(habitId, DateTime.now());
  }

  int completedOn(DateTime date) {
    final DateTime day = dateOnly(date);
    return _habits.where((Habit habit) => isCompleted(habit.id, day)).length;
  }

  int completionCountOn(DateTime date) => completedOn(date);

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  void toggle(String habitId, DateTime date) {
    final Set<String> completed = _completionsFor(habitId);
    final String key = dateKey(dateOnly(date));
    if (!completed.remove(key)) {
      completed.add(key);
    }
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String habitId, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name,
      icon: icon,
      color: color,
    );
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((Habit habit) => habit.id == habitId);
    _completions.remove(habitId);
    notifyListeners();
  }

  int streakFor(String habitId, {DateTime? now}) {
    DateTime day = dateOnly(now ?? DateTime.now());
    if (!isCompleted(habitId, day)) {
      day = day.subtract(const Duration(days: 1));
      if (!isCompleted(habitId, day)) {
        return 0;
      }
    }

    int count = 0;
    while (isCompleted(habitId, day) && count < 3650) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCompletions {
    int total = 0;
    for (final Set<String> days in _completions.values) {
      total += days.length;
    }
    return total;
  }

  int completionsInLastDays(int days, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    int total = 0;
    for (int i = 0; i < days; i++) {
      total += completedOn(today.subtract(Duration(days: i)));
    }
    return total;
  }

  int completionsForHabitInLastDays(
    String habitId,
    int days, {
    DateTime? now,
  }) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    int total = 0;
    for (int i = 0; i < days; i++) {
      if (isCompleted(habitId, today.subtract(Duration(days: i)))) {
        total++;
      }
    }
    return total;
  }

  List<double> weeklyProgress({DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    return List<double>.generate(7, (int index) {
      final DateTime day = today.subtract(Duration(days: 6 - index));
      return progressOn(day);
    });
  }

  void _seed() {
    final DateTime today = dateOnly(DateTime.now());
    final List<_Seed> seeds = <_Seed>[
      _Seed(
        'Drink water',
        Icons.water_drop_rounded,
        habitPalette[5],
        <int>[1, 2, 3, 4, 5],
      ),
      _Seed(
        'Move for 20 minutes',
        Icons.directions_walk_rounded,
        habitPalette[0],
        <int>[1, 2, 4],
      ),
      _Seed(
        'Read 10 pages',
        Icons.menu_book_rounded,
        habitPalette[1],
        <int>[1, 3, 5],
      ),
      _Seed(
        'Tidy for 5 minutes',
        Icons.cleaning_services_rounded,
        habitPalette[2],
        <int>[2],
      ),
    ];

    for (final _Seed seed in seeds) {
      final Habit habit = Habit(
        id: 'h${_nextId++}',
        name: seed.name,
        icon: seed.icon,
        color: seed.color,
      );
      _habits.add(habit);
      for (final int daysAgo in seed.backfill) {
        _completionsFor(habit.id).add(
          dateKey(today.subtract(Duration(days: daysAgo))),
        );
      }
    }
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found in the widget tree.');
    return scope!.notifier!;
  }
}

class _Seed {
  const _Seed(this.name, this.icon, this.color, this.backfill);

  final String name;
  final IconData icon;
  final Color color;
  final List<int> backfill;
}
