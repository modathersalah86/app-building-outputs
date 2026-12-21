import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DayProgress {
  const DayProgress({
    required this.day,
    required this.done,
    required this.total,
  });

  final DateTime day;
  final int done;
  final int total;

  double get fraction => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _addStarterHabits();
    }
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  int get habitCount => _habits.length;
  bool get isEmpty => _habits.isEmpty;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreak => _habits.fold(
        0,
        (best, habit) => habit.bestStreak > best ? habit.bestStreak : best,
      );

  void _addStarterHabits() {
    _habits.addAll(<Habit>[
      Habit(
        id: 'starter-water',
        title: 'Drink 6 glasses of water',
        emoji: '💧',
      ),
      Habit(
        id: 'starter-walk',
        title: 'Take a 10 minute walk',
        emoji: '🚶',
      ),
      Habit(
        id: 'starter-read',
        title: 'Read 5 pages',
        emoji: '📖',
      ),
    ]);
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int doneOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double progressOn(DateTime day) =>
      _habits.isEmpty ? 0 : doneOn(day) / _habits.length;

  bool isDoneOn(String id, DateTime day) =>
      habitById(id)?.isDoneOn(day) ?? false;

  bool toggle(String id, DateTime day) {
    final habit = habitById(id);
    if (habit == null) return false;
    habit.toggle(day);
    notifyListeners();
    return habit.isDoneOn(day);
  }

  void addHabit({required String title, required String emoji}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        title: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  List<DayProgress> lastDays(int count, {DateTime? end}) {
    final last = dateOnly(end ?? DateTime.now());
    return List<DayProgress>.generate(count, (index) {
      final day = addDays(last, index - (count - 1));
      return DayProgress(day: day, done: doneOn(day), total: _habits.length);
    });
  }
}
