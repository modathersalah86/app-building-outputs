import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;

  bool get isComplete => total > 0 && done == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _today = dateOnly(now ?? DateTime.now());
    _selectedDate = _today;
    _seed();
  }

  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completions = {};
  late final DateTime _today;
  late DateTime _selectedDate;
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => _today;

  DateTime get selectedDate => _selectedDate;

  bool get isTodaySelected => sameDay(_selectedDate, _today);

  int get habitCount => _habits.length;

  int get completedToday => completedCountFor(_today);

  int get todayRemaining {
    final remaining = _habits.length - completedToday;
    return remaining < 0 ? 0 : remaining;
  }

  List<DayProgress> get lastSevenDays {
    return List.generate(7, (index) {
      final date = _today.subtract(Duration(days: 6 - index));
      return DayProgress(
        date: date,
        done: completedCountFor(date),
        total: _habits.length,
      );
    });
  }

  int get weekCheckIns {
    return lastSevenDays.fold(0, (sum, day) => sum + day.done);
  }

  int get weekPerfectDays {
    return lastSevenDays.where((day) => day.isComplete).length;
  }

  double get weekCompletionRate {
    if (_habits.isEmpty) {
      return 0;
    }
    final possible = _habits.length * 7;
    return weekCheckIns / possible;
  }

  DayProgress? get bestDay {
    DayProgress? best;
    for (final day in lastSevenDays) {
      if (day.done == 0) {
        continue;
      }
      if (best == null || day.done > best.done) {
        best = day;
      }
    }
    return best;
  }

  bool isCompleted(String habitId, [DateTime? onDate]) {
    final key = dateKey(onDate ?? _selectedDate);
    return _completions[key]?.contains(habitId) ?? false;
  }

  int completedCountFor(DateTime date) {
    final completed = _completions[dateKey(date)];
    if (completed == null) {
      return 0;
    }
    var count = 0;
    for (final habit in _habits) {
      if (completed.contains(habit.id)) {
        count++;
      }
    }
    return count;
  }

  double progressFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountFor(date) / _habits.length;
  }

  int weeklyCountFor(Habit habit) {
    var count = 0;
    for (var offset = 0; offset < 7; offset++) {
      final date = _today.subtract(Duration(days: offset));
      if (isCompleted(habit.id, date)) {
        count++;
      }
    }
    return count;
  }

  int streakFor(Habit habit) {
    var cursor = _today;
    if (!isCompleted(habit.id, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (streak < 3650 && isCompleted(habit.id, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  bool hasHabitNamed(String name, {String? exceptId}) {
    final normalized = name.trim().toLowerCase();
    return _habits.any(
      (habit) =>
          habit.id != exceptId && habit.name.trim().toLowerCase() == normalized,
    );
  }

  void selectDate(DateTime date) {
    final normalized = dateOnly(date);
    final next = normalized.isAfter(_today) ? _today : normalized;
    if (sameDay(next, _selectedDate)) {
      return;
    }
    _selectedDate = next;
    notifyListeners();
  }

  void selectToday() {
    selectDate(_today);
  }

  void toggleHabit(String habitId, {DateTime? onDate}) {
    if (!_habits.any((habit) => habit.id == habitId)) {
      return;
    }

    final date = dateOnly(onDate ?? _selectedDate);
    if (date.isAfter(_today)) {
      return;
    }

    final key = dateKey(date);
    final completed = _completions.putIfAbsent(key, () => <String>{});
    if (!completed.add(habitId)) {
      completed.remove(habitId);
    }
    if (completed.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void updateHabit({
    required String id,
    required String name,
    required String emoji,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = Habit(id: id, name: trimmed, emoji: emoji);
    notifyListeners();
  }

  void deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits.removeAt(index);
    for (final completed in _completions.values) {
      completed.remove(id);
    }
    _completions.removeWhere((key, value) => value.isEmpty);
    notifyListeners();
  }

  void _seed() {
    final water = Habit(id: 'habit-${_nextId++}', name: 'Drink water', emoji: '💧');
    final move = Habit(
      id: 'habit-${_nextId++}',
      name: 'Move for 10 minutes',
      emoji: '🚶',
    );
    final unplug = Habit(
      id: 'habit-${_nextId++}',
      name: 'Unplug before bed',
      emoji: '🌙',
    );
    _habits.addAll([water, move, unplug]);

    for (var offset = 1; offset <= 6; offset++) {
      final date = _today.subtract(Duration(days: offset));
      if (offset != 2) {
        _markComplete(water.id, date);
      }
      if (offset.isEven) {
        _markComplete(move.id, date);
      }
      if (offset <= 3) {
        _markComplete(unplug.id, date);
      }
    }
  }

  void _markComplete(String habitId, DateTime date) {
    _completions.putIfAbsent(dateKey(date), () => <String>{}).add(habitId);
  }
}
