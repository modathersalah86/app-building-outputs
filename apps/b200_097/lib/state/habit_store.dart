import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int completedCount(DateTime date) =>
      _habits.where((Habit habit) => habit.isCompletedOn(date)).length;

  double progressFor(DateTime date) {
    if (total == 0) {
      return 0;
    }
    return completedCount(date) / total;
  }

  String _id() => 'habit-${_nextId++}';

  DateTime _daysAgo(int days) {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days));
  }

  void _seed() {
    _habits.addAll(<Habit>[
      Habit(
        id: _id(),
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF3A9BD8),
        completedDays: <String>{
          dayKey(_daysAgo(0)),
          dayKey(_daysAgo(1)),
          dayKey(_daysAgo(2)),
        },
      ),
      Habit(
        id: _id(),
        name: 'Read 20 minutes',
        emoji: '📚',
        color: const Color(0xFF8A63D2),
        completedDays: <String>{dayKey(_daysAgo(0))},
      ),
      Habit(
        id: _id(),
        name: 'Exercise',
        emoji: '🏃',
        color: const Color(0xFFE0803C),
        completedDays: <String>{},
      ),
      Habit(
        id: _id(),
        name: 'Meditate',
        emoji: '🧘',
        color: const Color(0xFF3FA88B),
        completedDays: <String>{dayKey(_daysAgo(1))},
      ),
    ]);
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: _id(),
        name: trimmed,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void toggle(Habit habit, DateTime date) {
    habit.toggle(date);
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    notifyListeners();
  }

  void resetDay(DateTime date) {
    final String key = dayKey(date);
    for (final Habit habit in _habits) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }
}
