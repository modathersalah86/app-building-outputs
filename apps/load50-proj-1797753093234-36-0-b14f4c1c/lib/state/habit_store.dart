import 'package:flutter/foundation.dart';

import '../dates.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({
    List<Habit>? habits,
    Map<String, Set<String>>? completions,
  })  : _habits = <Habit>[...?habits],
        _completions = <String, Set<String>>{
          for (final MapEntry<String, Set<String>> entry
              in (completions ?? const <String, Set<String>>{}).entries)
            entry.key: <String>{...entry.value},
        },
        _nextId = (habits?.length ?? 0) + 1;

  factory HabitStore.seeded() {
    final DateTime today = dateOnly(DateTime.now());
    final Habit water = Habit(
      id: 'h1',
      name: 'Drink water',
      emoji: '💧',
      createdAt: DateTime(today.year, today.month, today.day - 12),
    );
    final Habit read = Habit(
      id: 'h2',
      name: 'Read 10 pages',
      emoji: '📖',
      createdAt: DateTime(today.year, today.month, today.day - 9),
    );
    final Habit walk = Habit(
      id: 'h3',
      name: 'Walk 20 minutes',
      emoji: '🚶',
      createdAt: DateTime(today.year, today.month, today.day - 5),
    );

    String key(int daysAgo) => dateKey(
          DateTime(today.year, today.month, today.day - daysAgo),
        );

    return HabitStore(
      habits: <Habit>[water, read, walk],
      completions: <String, Set<String>>{
        water.id: <String>{key(1), key(2), key(3), key(5)},
        read.id: <String>{key(1), key(4), key(6)},
        walk.id: <String>{},
      },
    );
  }

  final List<Habit> _habits;
  final Map<String, Set<String>> _completions;
  int _nextId;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  bool isDone(Habit habit, DateTime day) {
    return _completions[habit.id]?.contains(dateKey(day)) ?? false;
  }

  int doneCount(DateTime day) {
    return _habits.where((Habit habit) => isDone(habit, day)).length;
  }

  double dayProgress(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  void toggle(Habit habit, DateTime day) {
    final Set<String> days =
        _completions.putIfAbsent(habit.id, () => <String>{});
    final String key = dateKey(day);
    if (!days.remove(key)) {
      days.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final Habit habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }

  int streak(Habit habit, {DateTime? now}) {
    DateTime day = dateOnly(now ?? DateTime.now());
    if (!isDone(habit, day)) {
      day = previousDay(day);
    }
    int count = 0;
    while (isDone(habit, day)) {
      count++;
      day = previousDay(day);
    }
    return count;
  }

  List<DayStat> lastDays(int count, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    return List<DayStat>.generate(count, (int index) {
      final DateTime day = DateTime(
        today.year,
        today.month,
        today.day - (count - 1 - index),
      );
      return DayStat(
        date: day,
        done: doneCount(day),
        total: _habits.length,
        isToday: index == count - 1,
      );
    });
  }

  int get totalCheckIns {
    return _completions.values.fold<int>(
      0,
      (int sum, Set<String> days) => sum + days.length,
    );
  }
}
