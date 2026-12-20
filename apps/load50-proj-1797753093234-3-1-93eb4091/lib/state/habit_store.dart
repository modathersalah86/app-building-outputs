import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isPerfect => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore.empty({DateTime? now}) : today = dateOnly(now ?? DateTime.now());

  HabitStore.seeded({DateTime? now})
      : today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime today;
  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  List<Habit> habitsFor(DateTime date) {
    return List.unmodifiable(
      _habits.where((habit) => habit.isEligibleOn(date)),
    );
  }

  int completedCountOn(DateTime date) {
    return _habits
        .where((habit) =>
            habit.isEligibleOn(date) && habit.isCompletedOn(date))
        .length;
  }

  int totalOn(DateTime date) {
    return _habits.where((habit) => habit.isEligibleOn(date)).length;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required String cue,
    required int colorIndex,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      cue: cue.trim(),
      colorIndex: colorIndex,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit(
    String id, {
    required String name,
    required String emoji,
    required String cue,
    required int colorIndex,
  }) {
    final habit = habitById(id);
    if (habit == null) return false;
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..cue = cue.trim()
      ..colorIndex = colorIndex;
    notifyListeners();
    return true;
  }

  bool deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length == before) return false;
    notifyListeners();
    return true;
  }

  bool toggleCompletion(String habitId, DateTime date) {
    final habit = habitById(habitId);
    if (habit == null) return false;
    final day = dateOnly(date);
    if (day.isAfter(today) || !habit.isEligibleOn(day)) {
      return habit.isCompletedOn(day);
    }
    final key = dateKey(day);
    final isNowDone = habit.completedDates.add(key);
    if (!isNowDone) {
      habit.completedDates.remove(key);
    }
    notifyListeners();
    return isNowDone;
  }

  int currentStreak(Habit habit, {DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? today);
    if (!habit.isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (habit.isEligibleOn(cursor) && habit.isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreak(Habit habit) {
    final keys = habit.completedDates.where((key) {
      final date = DateTime.parse(key);
      return !date.isAfter(today) && habit.isEligibleOn(date);
    }).toList()
      ..sort();

    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final key in keys) {
      final date = DateTime.parse(key);
      if (previous != null && dateKey(addDays(previous, 1)) == key) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = date;
    }
    return best;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = longestStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  int completedInLastSevenDays(Habit habit) {
    var count = 0;
    for (var i = 0; i < 7; i++) {
      final date = addDays(today, -i);
      if (habit.isEligibleOn(date) && habit.isCompletedOn(date)) {
        count++;
      }
    }
    return count;
  }

  int eligibleDaysInLastSevenDays(Habit habit) {
    final elapsed = daysBetween(habit.createdAt, today) + 1;
    if (elapsed < 1) return 0;
    return elapsed < 7 ? elapsed : 7;
  }

  List<DayProgress> lastSevenDays() {
    return List.generate(7, (index) {
      final date = addDays(today, index - 6);
      return DayProgress(
        date: date,
        completed: completedCountOn(date),
        total: totalOn(date),
      );
    });
  }

  void _seed() {
    const seeds = [
      (
        name: 'Morning stretch',
        emoji: '🧘',
        cue: 'After waking up',
        colorIndex: 0,
        days: [6, 5, 4, 3, 1, 0],
      ),
      (
        name: 'Drink 2L water',
        emoji: '💧',
        cue: 'Keep a bottle nearby',
        colorIndex: 1,
        days: [6, 5, 3, 2, 1, 0],
      ),
      (
        name: 'Read 10 pages',
        emoji: '📖',
        cue: 'Before bed',
        colorIndex: 2,
        days: [6, 5, 4, 2, 1],
      ),
      (
        name: 'Walk 20 minutes',
        emoji: '🚶',
        cue: 'After dinner',
        colorIndex: 3,
        days: [5, 4, 3, 1],
      ),
    ];

    for (final seed in seeds) {
      final completed = seed.days
          .map((offset) => dateKey(addDays(today, -offset)))
          .toSet();
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          name: seed.name,
          emoji: seed.emoji,
          cue: seed.cue,
          colorIndex: seed.colorIndex,
          createdAt: addDays(today, -30),
          completedDates: completed,
        ),
      );
    }
  }
}
