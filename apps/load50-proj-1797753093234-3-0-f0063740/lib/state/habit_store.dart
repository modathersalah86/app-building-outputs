import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

/// In-memory source of truth for habits and their completion history.
///
/// The store ships with a small set of starter habits and a short, realistic
/// history so the progress views have something meaningful to show right away.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, bool seed = true})
      : _clock = clock ?? DateTime.now {
    if (seed) {
      _seedDefaults();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  /// Habits scheduled for [day], grouped by time of day while preserving the
  /// order in which they were created inside each group.
  List<Habit> habitsForDay(DateTime day) {
    final positions = <String, int>{
      for (var i = 0; i < _habits.length; i++) _habits[i].id: i,
    };
    final scheduled =
        _habits.where((habit) => habit.isScheduledOn(day)).toList();
    scheduled.sort((a, b) {
      final byTime = a.timeOfDay.order.compareTo(b.timeOfDay.order);
      if (byTime != 0) {
        return byTime;
      }
      return (positions[a.id] ?? 0).compareTo(positions[b.id] ?? 0);
    });
    return scheduled;
  }

  /// Returns the number of completed and scheduled habits for [day].
  ///
  /// Days before a habit was created are not counted against it, so adding a
  /// habit today never makes past weeks look worse.
  ({int done, int total}) dayProgress(DateTime day) {
    final date = dateOnly(day);
    var done = 0;
    var total = 0;
    for (final habit in _habits) {
      if (date.isBefore(habit.createdOn) || !habit.isScheduledOn(date)) {
        continue;
      }
      total++;
      if (habit.isCompletedOn(date)) {
        done++;
      }
    }
    return (done: done, total: total);
  }

  /// The seven calendar days ending today, oldest first.
  List<DateTime> get lastSevenDays => <DateTime>[
        for (var offset = 6; offset >= 0; offset--) addDays(today, -offset),
      ];

  ({int done, int total}) get weeklyProgress {
    var done = 0;
    var total = 0;
    for (final day in lastSevenDays) {
      final progress = dayProgress(day);
      done += progress.done;
      total += progress.total;
    }
    return (done: done, total: total);
  }

  double get weeklyCompletionRate {
    final progress = weeklyProgress;
    if (progress.total == 0) {
      return 0;
    }
    return progress.done / progress.total;
  }

  int get totalCompletions {
    var count = 0;
    for (final habit in _habits) {
      count += habit.completions.length;
    }
    return count;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required HabitTime timeOfDay,
    required Set<int> weekdays,
  }) {
    final createdOn = today;
    final habit = Habit(
      id: 'habit_${createdOn.microsecondsSinceEpoch}_${_idCounter++}',
      name: name.trim(),
      emoji: emoji,
      timeOfDay: timeOfDay,
      weekdays: Set<int>.of(weekdays),
      createdOn: createdOn,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) {
      return;
    }
    _habits[index] = updated;
    notifyListeners();
  }

  /// Removes a habit and returns it with its old position so the UI can offer
  /// an undo action.
  ({Habit habit, int index})? deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return (habit: removed, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  /// Toggles [day] for one habit and returns whether it is now completed.
  bool toggleCompletion(String habitId, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return false;
    }
    final habit = _habits[index];
    final date = dateOnly(day);
    final updated = Set<DateTime>.of(habit.completions);
    final removed = updated.remove(date);
    final completed = !removed;
    if (completed) {
      updated.add(date);
    }
    _habits[index] = habit.copyWith(completions: updated);
    notifyListeners();
    return completed;
  }

  /// Marks every unfinished habit scheduled for [day] as done. Returns the
  /// ids that were changed so the caller can offer a one-step undo.
  List<String> completeAll(DateTime day) {
    final date = dateOnly(day);
    final touched = <String>[];
    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (!habit.isScheduledOn(date) || habit.isCompletedOn(date)) {
        continue;
      }
      touched.add(habit.id);
      _habits[i] = habit.copyWith(
        completions: <DateTime>{...habit.completions, date},
      );
    }
    if (touched.isNotEmpty) {
      notifyListeners();
    }
    return touched;
  }

  /// Reverts [completeAll] for the given ids on [day].
  void uncompleteHabits(Iterable<String> habitIds, DateTime day) {
    final date = dateOnly(day);
    final ids = habitIds.toSet();
    var changed = false;
    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (!ids.contains(habit.id) || !habit.isCompletedOn(date)) {
        continue;
      }
      final updated = Set<DateTime>.of(habit.completions)..remove(date);
      _habits[i] = habit.copyWith(completions: updated);
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  void _seedDefaults() {
    final base = today;
    final createdOn = addDays(base, -30);
    const everyDay = <int>{
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    };

    Habit starter({
      required String id,
      required String name,
      required String emoji,
      required HabitTime timeOfDay,
      required List<int> daysAgo,
    }) {
      return Habit(
        id: id,
        name: name,
        emoji: emoji,
        timeOfDay: timeOfDay,
        weekdays: everyDay,
        createdOn: createdOn,
        completions: daysAgo.map((offset) => addDays(base, -offset)).toSet(),
      );
    }

    _habits.addAll(<Habit>[
      starter(
        id: 'starter_water',
        name: 'Drink 2L water',
        emoji: '💧',
        timeOfDay: HabitTime.morning,
        daysAgo: const <int>[1, 2, 3, 4, 5, 7, 9, 10, 12],
      ),
      starter(
        id: 'starter_stretch',
        name: 'Stretch for 10 min',
        emoji: '🧘',
        timeOfDay: HabitTime.morning,
        daysAgo: const <int>[1, 2, 4, 5, 6, 8, 9, 12],
      ),
      starter(
        id: 'starter_read',
        name: 'Read 10 pages',
        emoji: '📖',
        timeOfDay: HabitTime.evening,
        daysAgo: const <int>[1, 3, 5, 6, 7, 8, 10, 11],
      ),
      starter(
        id: 'starter_walk',
        name: 'Walk after dinner',
        emoji: '🚶',
        timeOfDay: HabitTime.evening,
        daysAgo: const <int>[2, 3, 5, 7, 8, 10, 12],
      ),
    ]);
  }
}
