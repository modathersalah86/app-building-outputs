import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../util/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 100;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int doneCount(DateTime day) {
    return _habits.where((Habit habit) => habit.isDone(day)).length;
  }

  double progress(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  int bestStreak(DateTime today) {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _nextId += 1;
    _habits.add(Habit(id: 'habit-$_nextId', name: name, emoji: emoji));
    notifyListeners();
  }

  void updateHabit(Habit habit, String name, String emoji) {
    habit.name = name;
    habit.emoji = emoji;
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void insertHabit(Habit habit, int index) {
    final int target = index.clamp(0, _habits.length);
    _habits.insert(target, habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime today = dayOnly(DateTime.now());

    Habit drinkWater = Habit(id: 'habit-1', name: 'Drink water', emoji: '💧');
    _mark(drinkWater, today, <int>[1, 2, 3, 5]);

    Habit morningWalk = Habit(id: 'habit-2', name: 'Morning walk', emoji: '🚶');
    _mark(morningWalk, today, <int>[0, 1, 2, 4, 6]);

    Habit read = Habit(id: 'habit-3', name: 'Read 10 pages', emoji: '📖');
    _mark(read, today, <int>[2, 3]);

    Habit noPhone = Habit(
      id: 'habit-4',
      name: 'No phone before bed',
      emoji: '🌙',
    );
    _mark(noPhone, today, <int>[1]);

    Habit meditate = Habit(
      id: 'habit-5',
      name: 'Meditate for 5 minutes',
      emoji: '🧘',
    );
    _mark(meditate, today, <int>[]);

    _habits.addAll(<Habit>[drinkWater, morningWalk, read, noPhone, meditate]);
  }

  void _mark(Habit habit, DateTime today, List<int> daysAgo) {
    for (final int offset in daysAgo) {
      habit.doneDates.add(dateKey(today.subtract(Duration(days: offset))));
    }
  }
}
