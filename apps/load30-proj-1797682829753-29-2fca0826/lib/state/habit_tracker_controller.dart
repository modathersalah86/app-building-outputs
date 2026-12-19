import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// Completion numbers for a single day in the rolling seven-day window.
class DayCompletion {
  const DayCompletion({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
  bool get hasScheduled => scheduled > 0;
}

/// Weekly completion numbers for one habit.
class HabitWeeklyStat {
  const HabitWeeklyStat({required this.completed, required this.scheduled});

  final int completed;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
  int get percent => (ratio * 100).round();
}

/// A habit removed from the list, kept so that deletion can be undone.
class RemovedHabit {
  const RemovedHabit({required this.habit, required this.index});

  final Habit habit;
  final int index;
}

/// In-memory habit state. Everything is derived from the completion sets, so
/// streaks and progress are deterministic for a given day and habit list.
class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({DateTime Function()? now, bool seed = true})
      : _now = now ?? DateTime.now {
    if (seed) {
      _seedSampleHabits();
    }
  }

  final DateTime Function() _now;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dateOnly(_now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  /// The rolling seven-day window ending today, oldest first.
  List<DateTime> get lastSevenDays => <DateTime>[
        for (var offset = 6; offset >= 0; offset--) addDays(today, -offset),
      ];

  List<Habit> habitsScheduledOn(DateTime day) => <Habit>[
        for (final Habit habit in _habits)
          if (habit.isScheduledOn(day)) habit,
      ];

  List<Habit> get todayHabits => habitsScheduledOn(today);

  int scheduledCountOn(DateTime day) {
    var count = 0;
    for (final Habit habit in _habits) {
      if (habit.isScheduledOn(day)) {
        count++;
      }
    }
    return count;
  }

  int completedCountOn(DateTime day) {
    var count = 0;
    for (final Habit habit in _habits) {
      if (habit.isScheduledOn(day) && habit.isCompletedOn(day)) {
        count++;
      }
    }
    return count;
  }

  int get todayScheduledCount => scheduledCountOn(today);
  int get todayCompletedCount => completedCountOn(today);

  bool get allTodayDone {
    final int total = todayScheduledCount;
    return total > 0 && todayCompletedCount == total;
  }

  int get weeklyScheduled {
    var total = 0;
    for (final DateTime day in lastSevenDays) {
      total += scheduledCountOn(day);
    }
    return total;
  }

  int get weeklyCompleted {
    var total = 0;
    for (final DateTime day in lastSevenDays) {
      total += completedCountOn(day);
    }
    return total;
  }

  double get weeklyRate {
    final int scheduled = weeklyScheduled;
    return scheduled == 0 ? 0 : weeklyCompleted / scheduled;
  }

  List<DayCompletion> get weeklyDays => <DayCompletion>[
        for (final DateTime day in lastSevenDays)
          DayCompletion(
            date: day,
            scheduled: scheduledCountOn(day),
            completed: completedCountOn(day),
          ),
      ];

  HabitWeeklyStat weeklyFor(Habit habit) {
    var scheduled = 0;
    var completed = 0;
    for (final DateTime day in lastSevenDays) {
      if (habit.isScheduledOn(day)) {
        scheduled++;
        if (habit.isCompletedOn(day)) {
          completed++;
        }
      }
    }
    return HabitWeeklyStat(completed: completed, scheduled: scheduled);
  }

  /// Consecutive scheduled days completed, ending today (or yesterday when
  /// today's habit is still open). Rest days neither add nor break a streak.
  int currentStreak(Habit habit) {
    DateTime day = today;
    if (habit.isScheduledOn(day) && !habit.isCompletedOn(day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    var guard = 0;
    while (!day.isBefore(habit.createdAt) && guard < 3660) {
      if (habit.isScheduledOn(day)) {
        if (habit.isCompletedOn(day)) {
          streak++;
        } else {
          break;
        }
      }
      day = addDays(day, -1);
      guard++;
    }
    return streak;
  }

  /// Longest run of completed, scheduled days since the habit was created.
  int bestStreak(Habit habit) {
    var best = 0;
    var run = 0;
    DateTime day = habit.createdAt;
    final DateTime end = today;
    var guard = 0;
    while (!day.isAfter(end) && guard < 3660) {
      if (habit.isScheduledOn(day)) {
        if (habit.isCompletedOn(day)) {
          run++;
          best = math.max(best, run);
        } else {
          run = 0;
        }
      }
      day = addDays(day, 1);
      guard++;
    }
    return best;
  }

  int get bestStreakOverall {
    var best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, bestStreak(habit));
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final Habit habit in _habits) {
      total += habit.completions.length;
    }
    return total;
  }

  Habit addHabit({
    required String name,
    required int iconIndex,
    required Set<int> weekdays,
  }) {
    final Habit habit = Habit(
      id: _nextId++,
      name: name,
      iconIndex: iconIndex,
      weekdays: weekdays,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit({
    required int id,
    required String name,
    required int iconIndex,
    required Set<int> weekdays,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return false;
    }
    _habits[index] = _habits[index].copyWith(
      name: name,
      iconIndex: iconIndex,
      weekdays: weekdays,
    );
    notifyListeners();
    return true;
  }

  /// Flips the completion for [day] (today by default) and reports whether the
  /// habit is now marked done.
  bool toggleCompletion(int id, {DateTime? day}) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return false;
    }
    final Habit habit = _habits[index];
    final int key = dayKey(dateOnly(day ?? today));
    final Set<int> completions = Set<int>.of(habit.completions);
    final bool nowDone;
    if (completions.contains(key)) {
      completions.remove(key);
      nowDone = false;
    } else {
      completions.add(key);
      nowDone = true;
    }
    _habits[index] = habit.copyWith(completions: completions);
    notifyListeners();
    return nowDone;
  }

  RemovedHabit? removeHabit(int id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final Habit habit = _habits.removeAt(index);
    notifyListeners();
    return RemovedHabit(habit: habit, index: index);
  }

  void restoreHabit(RemovedHabit removed) {
    final int index = math.min(math.max(removed.index, 0), _habits.length);
    _habits.insert(index, removed.habit);
    notifyListeners();
  }

  void _seedSampleHabits() {
    final DateTime todayDate = today;
    final DateTime twoWeeksAgo = addDays(todayDate, -13);

    int keyFor(int daysAgo) => dayKey(addDays(todayDate, -daysAgo));

    _habits.add(
      Habit(
        id: _nextId++,
        name: 'Drink water',
        iconIndex: 0,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: twoWeeksAgo,
        completions: <int>{
          for (var daysAgo = 0; daysAgo <= 13; daysAgo++) keyFor(daysAgo),
        },
      ),
    );

    _habits.add(
      Habit(
        id: _nextId++,
        name: 'Read 10 pages',
        iconIndex: 1,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: twoWeeksAgo,
        completions: <int>{
          for (final int daysAgo in <int>[1, 2, 3, 4, 5, 6, 8, 9, 11, 12, 13])
            keyFor(daysAgo),
        },
      ),
    );

    _habits.add(
      Habit(
        id: _nextId++,
        name: 'Morning stretch',
        iconIndex: 3,
        weekdays: const <int>{1, 2, 3, 4, 5},
        createdAt: twoWeeksAgo,
        completions: <int>{
          for (var daysAgo = 1; daysAgo <= 13; daysAgo++)
            if (addDays(todayDate, -daysAgo).weekday <= 5 &&
                daysAgo != 9 &&
                daysAgo != 11)
              keyFor(daysAgo),
        },
      ),
    );

    _habits.add(
      Habit(
        id: _nextId++,
        name: 'Evening walk',
        iconIndex: 2,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: addDays(todayDate, -5),
        completions: <int>{
          for (var daysAgo = 1; daysAgo <= 5; daysAgo++) keyFor(daysAgo),
        },
      ),
    );
  }
}
