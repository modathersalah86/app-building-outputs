import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = [...?habits] {
    _nextId = _habits.length + 1;
  }

  factory HabitStore.seeded({DateTime? now}) {
    final today = dayOnly(now ?? DateTime.now());
    return HabitStore(
      habits: [
        Habit(
          id: 'habit-water',
          name: 'Drink water',
          emoji: '💧',
          color: const Color(0xFF2C7A7B),
          createdAt: shiftDays(today, -30),
          completedDays: {
            for (var i = 0; i < 4; i++) dayKey(shiftDays(today, -i)),
          },
        ),
        Habit(
          id: 'habit-read',
          name: 'Read 10 pages',
          emoji: '📖',
          color: const Color(0xFF3B5BA9),
          createdAt: shiftDays(today, -24),
          completedDays: {
            for (var i = 1; i < 5; i++) dayKey(shiftDays(today, -i)),
          },
        ),
        Habit(
          id: 'habit-walk',
          name: 'Walk outside',
          emoji: '🏃',
          color: const Color(0xFFB4552D),
          createdAt: shiftDays(today, -12),
          completedDays: {
            dayKey(today),
            dayKey(shiftDays(today, -2)),
          },
        ),
      ],
    );
  }

  final List<Habit> _habits;
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  void toggleHabitOn(String id, DateTime day) {
    final habit = habitById(id);
    if (habit == null) return;
    habit.toggle(day);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      color: color,
      createdAt: dayOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = habitById(id);
    if (habit == null) return;
    habit
      ..name = name
      ..emoji = emoji
      ..color = color;
    notifyListeners();
  }

  void deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int checkInsInLastDays(DateTime now, int days) {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInLastDays(now, days);
    }
    return total;
  }

  double completionRateInLastDays(DateTime now, int days) {
    if (_habits.isEmpty || days <= 0) return 0;
    final possible = _habits.length * days;
    return checkInsInLastDays(now, days) / possible;
  }
}
