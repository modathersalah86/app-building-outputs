import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';
import '../utils/date_helpers.dart';

@immutable
class DayStat {
  const DayStat({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

@immutable
class HabitStreak {
  const HabitStreak({required this.habit, required this.streak});

  final Habit habit;
  final int streak;
}

class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({DateTime? now})
      : _today = dateOnly(now ?? DateTime.now()) {
    _habits.addAll(_starterHabits());
    _seedStarterHistory();
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _weeklyGoalPercent = 80;
  int _nextHabitNumber = 1;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get weeklyGoalPercent => _weeklyGoalPercent;

  double get weeklyGoalRatio => _weeklyGoalPercent / 100;

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  List<Habit> scheduledHabitsOn(DateTime date) {
    return _habits
        .where((Habit habit) => habit.isScheduledOn(date))
        .toList(growable: false);
  }

  bool isCompleted(String habitId, DateTime date) {
    return _completions[dayKey(date)]?.contains(habitId) ?? false;
  }

  int completedCountOn(DateTime date) {
    final List<Habit> scheduled = scheduledHabitsOn(date);
    return scheduled.where((Habit habit) => isCompleted(habit.id, date)).length;
  }

  DayStat statFor(DateTime date) {
    final List<Habit> scheduled = scheduledHabitsOn(date);
    final int done =
        scheduled.where((Habit habit) => isCompleted(habit.id, date)).length;
    return DayStat(date: dateOnly(date), done: done, total: scheduled.length);
  }

  List<DayStat> recentDays(int count) {
    return List<DayStat>.generate(count, (int index) {
      final DateTime date = addDays(_today, -(count - 1 - index));
      return statFor(date);
    }, growable: false);
  }

  bool toggleHabit(String habitId, DateTime date) {
    final DateTime day = dateOnly(date);
    final Habit? habit = habitById(habitId);
    if (habit == null || !habit.isScheduledOn(day)) {
      return false;
    }
    if (day.isAfter(_today)) {
      return false;
    }

    final String key = dayKey(day);
    final Set<String> doneToday =
        _completions.putIfAbsent(key, () => <String>{});
    final bool wasDone = doneToday.contains(habitId);
    if (wasDone) {
      doneToday.remove(habitId);
      if (doneToday.isEmpty) {
        _completions.remove(key);
      }
    } else {
      doneToday.add(habitId);
    }
    notifyListeners();
    return !wasDone;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
    required Set<int> weekdays,
    String cue = '',
  }) {
    final Habit habit = Habit(
      id: _newHabitId(),
      name: name.trim(),
      icon: icon,
      color: color,
      weekdays: weekdays.isEmpty ? allWeekdays : weekdays,
      cue: cue.trim(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit.copyWith(
      name: habit.name.trim(),
      cue: habit.cue.trim(),
      weekdays: habit.weekdays.isEmpty ? allWeekdays : habit.weekdays,
    );
    notifyListeners();
  }

  DeletedHabit? deleteHabit(String habitId) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    final Set<String> completedDates = <String>{};
    for (final MapEntry<String, Set<String>> entry in _completions.entries) {
      if (entry.value.remove(habitId)) {
        completedDates.add(entry.key);
      }
    }
    _completions.removeWhere((_, Set<String> done) => done.isEmpty);
    notifyListeners();
    return DeletedHabit(
      habit: removed,
      index: index,
      completedDates: completedDates,
    );
  }

  void restoreHabit(DeletedHabit deleted) {
    if (_habits.any((Habit habit) => habit.id == deleted.habit.id)) {
      return;
    }
    _habits.insert(math.min(deleted.index, _habits.length), deleted.habit);
    for (final String key in deleted.completedDates) {
      _completions.putIfAbsent(key, () => <String>{}).add(deleted.habit.id);
    }
    notifyListeners();
  }

  void setWeeklyGoal(int percent) {
    final int next = percent.clamp(50, 100).toInt();
    if (next == _weeklyGoalPercent) {
      return;
    }
    _weeklyGoalPercent = next;
    notifyListeners();
  }

  int streakFor(Habit habit) {
    DateTime cursor = _today;
    if (habit.isScheduledOn(cursor) && !isCompleted(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }

    int streak = 0;
    for (int index = 0; index < 400; index++) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, streakFor(habit));
    }
    return best;
  }

  List<HabitStreak> habitStreaks() {
    final List<HabitStreak> streaks = _habits
        .map((Habit habit) =>
            HabitStreak(habit: habit, streak: streakFor(habit)))
        .toList();
    streaks.sort((HabitStreak a, HabitStreak b) {
      final int byStreak = b.streak.compareTo(a.streak);
      if (byStreak != 0) {
        return byStreak;
      }
      return _habits.indexOf(a.habit).compareTo(_habits.indexOf(b.habit));
    });
    return List<HabitStreak>.unmodifiable(streaks);
  }

  int perfectDays(int window) {
    int count = 0;
    for (int offset = 0; offset < window; offset++) {
      final DateTime day = addDays(_today, -offset);
      final List<Habit> scheduled = scheduledHabitsOn(day);
      if (scheduled.isEmpty) {
        continue;
      }
      final bool allDone =
          scheduled.every((Habit habit) => isCompleted(habit.id, day));
      if (allDone) {
        count++;
      }
    }
    return count;
  }

  String _newHabitId() {
    String id;
    do {
      id = 'habit-${_nextHabitNumber++}';
    } while (_habits.any((Habit habit) => habit.id == id));
    return id;
  }

  List<Habit> _starterHabits() {
    return <Habit>[
      Habit(
        id: 'starter-water',
        name: 'Drink 2L water',
        icon: Icons.water_drop_rounded,
        color: habitTones[0].color,
        weekdays: allWeekdays,
        cue: 'Refill your bottle after breakfast',
      ),
      Habit(
        id: 'starter-move',
        name: 'Move for 20 minutes',
        icon: Icons.directions_run_rounded,
        color: habitTones[5].color,
        weekdays: <int>{...weekdaySet, DateTime.saturday},
        cue: 'A walk counts. So does dancing.',
      ),
      Habit(
        id: 'starter-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: habitTones[2].color,
        weekdays: allWeekdays,
        cue: 'Paper or screen, just ten pages',
      ),
      Habit(
        id: 'starter-lights',
        name: 'Lights out by 11',
        icon: Icons.bedtime_rounded,
        color: habitTones[3].color,
        weekdays: allWeekdays,
        cue: 'Screens away, alarm set',
      ),
    ];
  }

  void _seedStarterHistory() {
    for (int offset = 1; offset <= 35; offset++) {
      final DateTime day = addDays(_today, -offset);
      for (final Habit habit in _habits) {
        if (!habit.isScheduledOn(day)) {
          continue;
        }
        if (_starterDone(habit.id, offset)) {
          _setCompleted(habit.id, day, true);
        }
      }
    }
  }

  bool _starterDone(String habitId, int offset) {
    switch (habitId) {
      case 'starter-water':
        return offset <= 8 || offset % 4 != 0;
      case 'starter-move':
        return offset <= 4 || (offset >= 6 && offset % 3 != 0);
      case 'starter-read':
        return offset == 1 ||
            (offset >= 3 && offset <= 4) ||
            (offset >= 8 && offset % 2 == 0);
      case 'starter-lights':
        return offset <= 2 ||
            (offset >= 4 && offset <= 6) ||
            (offset > 8 && offset % 3 != 1);
      default:
        return false;
    }
  }

  void _setCompleted(String habitId, DateTime date, bool done) {
    final String key = dayKey(date);
    if (done) {
      _completions.putIfAbsent(key, () => <String>{}).add(habitId);
    } else {
      _completions[key]?.remove(habitId);
      if (_completions[key]?.isEmpty ?? false) {
        _completions.remove(key);
      }
    }
  }
}
