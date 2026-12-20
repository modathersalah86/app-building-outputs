import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  double completionRatio(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DateTime> recentDays(int count) {
    final days = <DateTime>[];
    for (var offset = count - 1; offset >= 0; offset--) {
      days.add(DateTime(today.year, today.month, today.day - offset));
    }
    return days;
  }

  void toggleToday(Habit habit) {
    habit.toggleOn(today);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        emoji: emoji,
        createdOn: today,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final now = today;
    DateTime daysAgo(int days) => DateTime(now.year, now.month, now.day - days);

    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink water',
        emoji: '💧',
        createdOn: daysAgo(21),
        completedDays: {
          dateKey(daysAgo(0)),
          dateKey(daysAgo(1)),
          dateKey(daysAgo(2)),
          dateKey(daysAgo(3)),
          dateKey(daysAgo(5)),
          dateKey(daysAgo(6)),
        },
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📖',
        createdOn: daysAgo(18),
        completedDays: {
          dateKey(daysAgo(1)),
          dateKey(daysAgo(2)),
          dateKey(daysAgo(4)),
          dateKey(daysAgo(6)),
        },
      ),
      Habit(
        id: 'move',
        name: 'Move for 20 minutes',
        emoji: '🏃',
        createdOn: daysAgo(14),
        completedDays: {
          dateKey(daysAgo(2)),
          dateKey(daysAgo(3)),
          dateKey(daysAgo(5)),
        },
      ),
    ]);
  }
}
