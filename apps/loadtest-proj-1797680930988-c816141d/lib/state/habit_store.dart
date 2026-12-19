import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.day,
    required this.completed,
    required this.total,
  });

  final DateTime day;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  int get totalHabits => _habits.length;
  bool get isEmpty => _habits.isEmpty;

  String _newId() => 'habit_${_nextId++}';

  void _seed() {
    final today = dateOnly(DateTime.now());
    DateTime ago(int days) => today.subtract(Duration(days: days));

    String key(DateTime day) => dayKey(day);

    _habits.addAll(<Habit>[
      Habit(
        id: _newId(),
        name: 'Morning walk',
        emoji: '🚶',
        createdAt: ago(30),
        completedDays: <String>{
          for (var i = 1; i <= 7; i++) key(ago(i)),
        },
      ),
      Habit(
        id: _newId(),
        name: 'Read 20 minutes',
        emoji: '📖',
        createdAt: ago(30),
        completedDays: <String>{
          key(today),
          key(ago(1)),
          key(ago(2)),
          key(ago(4)),
        },
      ),
      Habit(
        id: _newId(),
        name: 'Drink 8 glasses',
        emoji: '💧',
        createdAt: ago(30),
        completedDays: <String>{
          key(today),
          key(ago(2)),
          key(ago(3)),
          key(ago(5)),
          key(ago(6)),
        },
      ),
      Habit(
        id: _newId(),
        name: 'Evening journal',
        emoji: '📝',
        createdAt: ago(30),
      ),
    ]);
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isCompleted(Habit habit, DateTime day) => habit.isCompletedOn(day);

  int completedCount(DateTime day) {
    var count = 0;
    for (final habit in _habits) {
      if (habit.isCompletedOn(day)) count++;
    }
    return count;
  }

  bool allDone(DateTime day) =>
      _habits.isNotEmpty && completedCount(day) == _habits.length;

  double completionFor(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedCount(day) / _habits.length;
  }

  void toggleHabit(String id, DateTime day) {
    final habit = habitById(id);
    if (habit == null) return;
    final key = dayKey(day);
    if (!habit.completedDays.add(key)) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      createdAt: dateOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (habitById(habit.id) != null) return;
    _habits.add(habit);
    notifyListeners();
  }

  List<DayProgress> lastSevenDays(DateTime today) {
    final end = dateOnly(today);
    return List<DayProgress>.generate(7, (index) {
      final day = end.subtract(Duration(days: 6 - index));
      return DayProgress(
        day: day,
        completed: completedCount(day),
        total: _habits.length,
      );
    });
  }

  double weeklyAverage(DateTime today) {
    if (_habits.isEmpty) return 0;
    final days = lastSevenDays(today);
    var completed = 0;
    for (final day in days) {
      completed += day.completed;
    }
    return completed / (days.length * _habits.length);
  }

  int bestCurrentStreak(DateTime today) {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int bestEverStreak() {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak();
      if (streak > best) best = streak;
    }
    return best;
  }

  List<Habit> habitsByStreak(DateTime today) {
    final sorted = List<Habit>.from(_habits);
    sorted.sort((a, b) {
      final byStreak = b.currentStreak(today).compareTo(a.currentStreak(today));
      if (byStreak != 0) return byStreak;
      return a.name.compareTo(b.name);
    });
    return sorted;
  }
}
