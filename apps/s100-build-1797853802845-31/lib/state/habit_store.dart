import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? _seedHabits();

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  int get totalCheckIns {
    return _habits.fold<int>(
      0,
      (total, habit) => total + habit.completedDates.length,
    );
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  int completedOn(DateTime date) {
    return _habits.where((habit) => habit.isCompletedOn(date)).length;
  }

  double progressFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  void toggleHabit(String id, {DateTime? date}) {
    final habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggle(date ?? DateTime.now());
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_habits.length}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: _nextColorIndex(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
  }) {
    final habit = habitById(id);
    if (habit == null) {
      return;
    }
    habit
      ..name = name.trim()
      ..emoji = emoji;
    notifyListeners();
  }

  int deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return -1;
    }
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int currentStreak(Habit habit, {DateTime? reference}) {
    var day = dateOnly(reference ?? DateTime.now());
    if (!habit.isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (habit.isCompletedOn(day)) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
      if (streak > 3650) {
        break;
      }
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDates.isEmpty) {
      return 0;
    }
    final days = habit.completedDates
        .map((key) => dateOnly(DateTime.parse(key)))
        .toList()
      ..sort();

    var best = 1;
    var running = 1;
    for (var index = 1; index < days.length; index += 1) {
      final gap = days[index].difference(days[index - 1]).inDays;
      if (gap == 1) {
        running += 1;
        if (running > best) {
          best = running;
        }
      } else if (gap > 1) {
        running = 1;
      }
    }
    return best;
  }

  int get maxCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get maxBestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = bestStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int completionsInWindow(int days, {DateTime? end}) {
    final window = lastDays(days, end: end);
    var total = 0;
    for (final day in window) {
      total += completedOn(day);
    }
    return total;
  }

  double weeklyCompletionRate(int days, {DateTime? end}) {
    if (_habits.isEmpty || days <= 0) {
      return 0;
    }
    return completionsInWindow(days, end: end) / (_habits.length * days);
  }

  double completionRateFor(
    Habit habit,
    int days, {
    DateTime? end,
  }) {
    if (days <= 0) {
      return 0;
    }
    final window = lastDays(days, end: end);
    var completed = 0;
    for (final day in window) {
      if (habit.isCompletedOn(day)) {
        completed += 1;
      }
    }
    return completed / days;
  }

  int perfectDays(int days, {DateTime? end}) {
    if (_habits.isEmpty) {
      return 0;
    }
    final window = lastDays(days, end: end);
    var perfect = 0;
    for (final day in window) {
      if (completedOn(day) == _habits.length) {
        perfect += 1;
      }
    }
    return perfect;
  }

  List<int> completionsPerDay(int days, {DateTime? end}) {
    return lastDays(days, end: end).map(completedOn).toList(growable: false);
  }

  int _nextColorIndex() {
    final counts = <int>[0, 0, 0, 0];
    for (final habit in _habits) {
      counts[habit.colorIndex % 4] += 1;
    }
    var bestIndex = 0;
    for (var index = 1; index < counts.length; index += 1) {
      if (counts[index] < counts[bestIndex]) {
        bestIndex = index;
      }
    }
    return bestIndex;
  }

  static List<Habit> _seedHabits() {
    final today = dateOnly(DateTime.now());

    String keyFor(int daysAgo) {
      return dayKey(today.subtract(Duration(days: daysAgo)));
    }

    return <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        colorIndex: 0,
        completedDates: <String>{
          keyFor(0),
          keyFor(1),
          keyFor(2),
          keyFor(4),
        },
      ),
      Habit(
        id: 'seed-walk',
        name: 'Take a 10 minute walk',
        emoji: '🚶',
        colorIndex: 1,
        completedDates: <String>{
          keyFor(1),
          keyFor(2),
          keyFor(3),
          keyFor(5),
          keyFor(6),
        },
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        colorIndex: 2,
        completedDates: <String>{
          keyFor(0),
          keyFor(2),
          keyFor(3),
          keyFor(5),
        },
      ),
    ];
  }
}
