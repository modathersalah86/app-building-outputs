import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) {
    _seed(today ?? DateTime.now());
  }

  final List<Habit> _habits = [];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get habitCount => _habits.length;

  int completedCountOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  double completionRateOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountOn(day) / _habits.length;
  }

  int bestStreak(DateTime today) => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  List<double> weeklyRates(DateTime today) => [
        for (var i = 6; i >= 0; i -= 1) completionRateOn(daysBefore(today, i)),
      ];

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      color: color,
      createdAt: dateOnly(DateTime.now()),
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
    final habit = _find(id);
    if (habit == null) {
      return;
    }
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggle(DateTime day, Habit habit) {
    habit.toggle(day);
    notifyListeners();
  }

  Habit? _find(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  String _newId() {
    _nextId += 1;
    return 'habit-$_nextId';
  }

  void _seed(DateTime today) {
    final base = dateOnly(today);
    _habits.addAll([
      _seededHabit(
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF2F6FED),
        base: base,
        createdDaysAgo: 30,
        completedDaysAgo: const [1, 2, 3, 4, 5, 6, 8, 9, 10],
      ),
      _seededHabit(
        name: 'Read 10 pages',
        emoji: '📖',
        color: const Color(0xFF5B5BD6),
        base: base,
        createdDaysAgo: 21,
        completedDaysAgo: const [1, 2, 4, 5, 7, 8, 11],
      ),
      _seededHabit(
        name: 'Morning walk',
        emoji: '🚶',
        color: const Color(0xFFB26A00),
        base: base,
        createdDaysAgo: 14,
        completedDaysAgo: const [1, 3, 5, 6, 9, 10, 12],
      ),
    ]);
  }

  Habit _seededHabit({
    required String name,
    required String emoji,
    required Color color,
    required DateTime base,
    required int createdDaysAgo,
    required List<int> completedDaysAgo,
  }) {
    return Habit(
      id: _newId(),
      name: name,
      emoji: emoji,
      color: color,
      createdAt: daysBefore(base, createdDaysAgo),
      completedDays: [
        for (final offset in completedDaysAgo) daysBefore(base, offset),
      ],
    );
  }
}
