import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _lastKnownDay = dateKey(today);
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;
  late String _lastKnownDay;

  DateTime get now => _clock();

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  List<Habit> get activeHabits =>
      List<Habit>.unmodifiable(_habits.where((habit) => habit.isActive));

  List<Habit> get pausedHabits =>
      List<Habit>.unmodifiable(_habits.where((habit) => habit.isPaused));

  int get activeCount => _habits.where((habit) => habit.isActive).length;

  int get pausedCount => _habits.where((habit) => habit.isPaused).length;

  int get completedTodayCount {
    final day = today;
    return _habits
        .where((habit) => habit.isActive && habit.isCompletedOn(day))
        .length;
  }

  bool get allDone {
    final active = activeHabits;
    if (active.isEmpty) {
      return false;
    }
    final day = today;
    return active.every((habit) => habit.isCompletedOn(day));
  }

  double get todayProgress {
    final active = activeHabits;
    if (active.isEmpty) {
      return 0;
    }
    final day = today;
    final done = active.where((habit) => habit.isCompletedOn(day)).length;
    return done / active.length;
  }

  DayPart get suggestedDayPart {
    final hour = now.hour;
    if (hour < 12) {
      return DayPart.morning;
    }
    if (hour < 17) {
      return DayPart.afternoon;
    }
    return DayPart.evening;
  }

  List<Habit> activeHabitsFor(DayPart part) {
    return List<Habit>.unmodifiable(
      _habits.where((habit) => habit.isActive && habit.dayPart == part),
    );
  }

  bool isNameTaken(String name, {String? excludeId}) {
    final normalized = name.trim().toLowerCase();
    return _habits.any(
      (habit) =>
          habit.id != excludeId &&
          habit.name.trim().toLowerCase() == normalized,
    );
  }

  Habit addHabit(HabitDraft draft) {
    final habit = Habit(
      id: _nextId(),
      name: draft.name.trim(),
      icon: draft.icon,
      tone: draft.tone,
      dayPart: draft.dayPart,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: draft.name.trim(),
      icon: draft.icon,
      tone: draft.tone,
      dayPart: draft.dayPart,
    );
    notifyListeners();
  }

  bool toggleToday(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final habit = _habits[index];
    final key = dateKey(today);
    final nextKeys = Set<String>.of(habit.completedKeys);
    final nowDone = !nextKeys.remove(key);
    if (nowDone) {
      nextKeys.add(key);
    }
    _habits[index] = habit.copyWith(completedKeys: nextKeys);
    notifyListeners();
    return nowDone;
  }

  void setActive(String id, bool active) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1 || _habits[index].isActive == active) {
      return;
    }
    _habits[index] = _habits[index].copyWith(isActive: active);
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void refreshDay() {
    final currentDay = dateKey(today);
    if (currentDay != _lastKnownDay) {
      _lastKnownDay = currentDay;
      notifyListeners();
    }
  }

  int completionsOn(DateTime date) {
    final active = activeHabits;
    return active.where((habit) => habit.isCompletedOn(date)).length;
  }

  List<DayProgress> lastDays(int count) {
    final day = today;
    final total = activeCount;
    return List<DayProgress>.generate(count, (index) {
      final date = addDays(day, index - (count - 1));
      return DayProgress(
        date: date,
        completed: completionsOn(date),
        total: total,
      );
    });
  }

  int totalCheckInsInLastDays(int days) {
    final day = today;
    var total = 0;
    for (var offset = 0; offset < days; offset++) {
      total += completionsOn(addDays(day, -offset));
    }
    return total;
  }

  int possibleCheckInsInLastDays(int days) => activeCount * days;

  double completionRateInLastDays(int days) {
    final possible = possibleCheckInsInLastDays(days);
    if (possible == 0) {
      return 0;
    }
    return totalCheckInsInLastDays(days) / possible;
  }

  int get bestActiveStreak {
    final day = today;
    var best = 0;
    for (final habit in activeHabits) {
      best = math.max(best, habit.currentStreak(day));
    }
    return best;
  }

  double habitRateInLastDays(Habit habit, int days) =>
      habit.completionRateInLastDays(today, days);

  String _nextId() => 'habit-${++_idCounter}';

  void _seed() {
    final day = today;

    Set<String> keysFor(bool Function(int daysAgo) rule) {
      final keys = <String>{};
      for (var offset = 0; offset <= 14; offset++) {
        if (rule(offset)) {
          keys.add(dateKey(addDays(day, -offset)));
        }
      }
      return keys;
    }

    _habits.addAll(<Habit>[
      Habit(
        id: _nextId(),
        name: 'Morning stretch',
        icon: Icons.self_improvement,
        tone: HabitTone.indigo,
        dayPart: DayPart.morning,
        createdAt: addDays(day, -30),
        completedKeys: keysFor(
          (offset) =>
              (offset >= 1 && offset <= 8) || (offset >= 10 && offset <= 14),
        ),
      ),
      Habit(
        id: _nextId(),
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        tone: HabitTone.ocean,
        dayPart: DayPart.morning,
        createdAt: addDays(day, -40),
        completedKeys: keysFor((offset) => offset <= 13),
      ),
      Habit(
        id: _nextId(),
        name: 'Walk 20 minutes',
        icon: Icons.directions_walk,
        tone: HabitTone.honey,
        dayPart: DayPart.afternoon,
        createdAt: addDays(day, -25),
        completedKeys: keysFor(
          (offset) =>
              (offset >= 2 && offset <= 4) ||
              (offset >= 6 && offset <= 8) ||
              (offset >= 10 && offset <= 12),
        ),
      ),
      Habit(
        id: _nextId(),
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        tone: HabitTone.berry,
        dayPart: DayPart.evening,
        createdAt: addDays(day, -35),
        completedKeys: keysFor(
          (offset) =>
              offset <= 4 ||
              (offset >= 6 && offset <= 8) ||
              (offset >= 10 && offset <= 13),
        ),
      ),
      Habit(
        id: _nextId(),
        name: 'Plan tomorrow',
        icon: Icons.checklist_rounded,
        tone: HabitTone.forest,
        dayPart: DayPart.evening,
        createdAt: addDays(day, -20),
        completedKeys: keysFor(
          (offset) =>
              offset <= 1 ||
              (offset >= 3 && offset <= 6) ||
              (offset >= 8 && offset <= 10) ||
              offset == 12 ||
              offset == 13,
        ),
      ),
    ]);
  }
}
