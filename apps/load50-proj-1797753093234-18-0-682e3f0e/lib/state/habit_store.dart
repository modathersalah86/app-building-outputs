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
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  DateTime get today => dateOnly(DateTime.now());

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int get bestStreak => _habits.fold(
        0,
        (best, habit) =>
            habit.longestStreak() > best ? habit.longestStreak() : best,
      );

  int get longestActiveStreak => _habits.fold(
        0,
        (best, habit) => habit.currentStreak(today) > best
            ? habit.currentStreak(today)
            : best,
      );

  int get checkInsThisWeek => _lastSevenDays.fold(
        0,
        (sum, day) => sum + day.completed,
      );

  List<DayProgress> get _lastSevenDays {
    final result = <DayProgress>[];
    for (var offset = 6; offset >= 0; offset -= 1) {
      final day = today.subtract(Duration(days: offset));
      final completed =
          _habits.where((habit) => habit.isCompletedOn(day)).length;
      result.add(
        DayProgress(day: day, completed: completed, total: _habits.length),
      );
    }
    return result;
  }

  List<DayProgress> get lastSevenDays => _lastSevenDays;

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: name.trim(),
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit
      ..name = name.trim()
      ..emoji = emoji;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void resetToSamples() {
    _habits.clear();
    _nextId = 1;
    _seed();
    notifyListeners();
  }

  void _seed() {
    final base = dateOnly(DateTime.now());

    Habit seedHabit(String id, String name, String emoji, List<int> daysAgo) {
      final habit = Habit(id: id, name: name, emoji: emoji);
      for (final offset in daysAgo) {
        habit.markCompleted(base.subtract(Duration(days: offset)));
      }
      return habit;
    }

    _habits
      ..add(
        seedHabit('walk', 'Morning walk', '🚶', <int>[0, 1, 2, 3, 4]),
      )
      ..add(
        seedHabit('read', 'Read 10 pages', '📖', <int>[0, 1, 2, 4, 6]),
      )
      ..add(
        seedHabit('water', 'Drink water', '💧', <int>[0, 2, 3, 5, 6]),
      )
      ..add(
        seedHabit('stretch', 'Evening stretch', '🧘', <int>[1, 2, 5]),
      );
  }
}
