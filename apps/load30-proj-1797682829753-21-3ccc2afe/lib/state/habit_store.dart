import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

DateTime dayKey(DateTime date) => DateTime(date.year, date.month, date.day);

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;
  int get habitCount => _habits.length;

  Habit? habitById(String id) {
    for (final Habit habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool isCompleted(Habit habit, DateTime date) =>
      habit.completions.contains(dayKey(date));

  void toggleCompletion(Habit habit, [DateTime? date]) {
    final DateTime key = dayKey(date ?? DateTime.now());
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  int completedOn(DateTime date) {
    final DateTime key = dayKey(date);
    return _habits
        .where((Habit habit) => habit.completions.contains(key))
        .length;
  }

  double completionFor(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    _habits.add(Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
    ));
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit) {
    if (!_habits.contains(habit)) {
      _habits.insert(0, habit);
      notifyListeners();
    }
  }

  int currentStreak(Habit habit, [DateTime? from]) {
    final DateTime today = dayKey(from ?? DateTime.now());
    DateTime cursor = today;
    if (!habit.completions.contains(cursor)) {
      cursor = today.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (habit.completions.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns =>
      _habits.fold(0, (int sum, Habit habit) => sum + habit.completions.length);

  List<DateTime> lastDays(int count, [DateTime? end]) {
    final DateTime last = dayKey(end ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (int index) => last.subtract(Duration(days: count - 1 - index)),
    );
  }

  int completedInRange(DateTime start, DateTime end) {
    final DateTime first = dayKey(start);
    final DateTime last = dayKey(end);
    int total = 0;
    for (final Habit habit in _habits) {
      for (final DateTime day in habit.completions) {
        if (!day.isBefore(first) && !day.isAfter(last)) {
          total++;
        }
      }
    }
    return total;
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final List<Habit> starter = <Habit>[
      Habit(
        id: 'h${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        color: habitPalette[1],
      ),
      Habit(
        id: 'h${_nextId++}',
        name: 'Read 10 pages',
        emoji: '📖',
        color: habitPalette[2],
      ),
      Habit(
        id: 'h${_nextId++}',
        name: 'Morning walk',
        emoji: '🚶',
        color: habitPalette[0],
      ),
      Habit(
        id: 'h${_nextId++}',
        name: 'Meditate',
        emoji: '🧘',
        color: habitPalette[3],
      ),
    ];

    for (int index = 0; index < starter.length; index++) {
      final Habit habit = starter[index];
      for (int offset = 1; offset <= index + 2; offset++) {
        habit.completions
            .add(dayKey(now.subtract(Duration(days: offset))));
      }
    }

    _habits.addAll(starter);
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
