import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  HabitStore.empty();

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  int doneOn(DateTime day) {
    final DateTime normalized = dateOnly(day);
    return _habits.where((Habit habit) {
      return habit.isCompletedOn(normalized);
    }).length;
  }

  double completionRateForDays(DateTime endDay, int days) {
    if (_habits.isEmpty || days <= 0) {
      return 0;
    }
    int completions = 0;
    for (final Habit habit in _habits) {
      completions += habit.completionsInLastDays(endDay, days);
    }
    return completions / (_habits.length * days);
  }

  int bestCurrentStreak(DateTime today) {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required int accentIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      accentIndex: accentIndex,
      createdAt: dateOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit(
    String id, {
    String? name,
    IconData? icon,
    int? accentIndex,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final Habit habit = _habits[index];
    final String? trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      habit.name = trimmedName;
    }
    if (icon != null) {
      habit.icon = icon;
    }
    if (accentIndex != null) {
      habit.accentIndex = accentIndex;
    }
    notifyListeners();
    return true;
  }

  bool toggleHabit(String id, DateTime day) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final Habit habit = _habits[index];
    final bool nextValue = !habit.isCompletedOn(day);
    habit.setCompleted(day, nextValue);
    notifyListeners();
    return nextValue;
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return (habit: removed, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    final int safeIndex =
        index < 0 ? 0 : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final DateTime today = dateOnly(now);
    final DateTime createdAt =
        DateTime(today.year, today.month, today.day - 21);

    void mark(Habit habit, List<int> daysAgo) {
      for (final int offset in daysAgo) {
        habit.completedDates.add(
          DateTime(today.year, today.month, today.day - offset),
        );
      }
    }

    final Habit walk = Habit(
      id: 'seed-walk',
      name: 'Morning walk',
      icon: Icons.directions_walk_rounded,
      accentIndex: 0,
      createdAt: createdAt,
    );
    mark(walk, <int>[1, 2, 3, 4, 5]);

    final Habit read = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      icon: Icons.menu_book_rounded,
      accentIndex: 1,
      createdAt: createdAt,
    );
    mark(read, <int>[0, 1, 2, 4, 5, 6]);

    final Habit water = Habit(
      id: 'seed-water',
      name: 'Drink more water',
      icon: Icons.water_drop_rounded,
      accentIndex: 2,
      createdAt: createdAt,
    );
    mark(water, <int>[0, 2, 3, 5]);

    final Habit stretch = Habit(
      id: 'seed-stretch',
      name: 'Evening stretch',
      icon: Icons.self_improvement_rounded,
      accentIndex: 3,
      createdAt: createdAt,
    );
    mark(stretch, <int>[1, 3, 4, 6]);

    _habits.addAll(<Habit>[walk, read, water, stretch]);
    _nextId = 5;
  }
}
