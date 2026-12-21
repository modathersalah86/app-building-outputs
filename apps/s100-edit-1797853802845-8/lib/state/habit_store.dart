import 'package:flutter/foundation.dart';

import '../models/habit.dart';

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    final today = dateOnly(_clock());
    _habits = habits ?? _seedHabits(today);
  }

  final DateTime Function() _clock;
  late final List<Habit> _habits;
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dateOnly(_clock());

  String get dateLabel =>
      '${_weekdayNames[today.weekday - 1]}, ${_monthNames[today.month - 1]} ${today.day}';

  int get totalHabits => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.streakEndingOn(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double completionForDay(DateTime day) =>
      _habits.isEmpty ? 0 : completionsOn(day) / _habits.length;

  int get completionsThisWeek {
    var total = 0;
    for (var i = 0; i < 7; i++) {
      final day = DateTime(today.year, today.month, today.day - i);
      total += completionsOn(day);
    }
    return total;
  }

  List<DateTime> get lastSevenDays => List<DateTime>.generate(
        7,
        (index) => DateTime(today.year, today.month, today.day - (6 - index)),
      );

  void toggle(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
        name: name,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, {int? index}) {
    if (_habits.contains(habit)) return;
    final position = index == null ? _habits.length : index.clamp(0, _habits.length);
    _habits.insert(position, habit);
    notifyListeners();
  }

  static List<Habit> _seedHabits(DateTime today) {
    String key(int daysAgo) => dayKey(
          DateTime(today.year, today.month, today.day - daysAgo),
        );

    return <Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        completedDays: <String>{key(1), key(2), key(3)},
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk for 10 minutes',
        emoji: '🚶',
        completedDays: <String>{key(1), key(2)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 5 pages',
        emoji: '📖',
        completedDays: <String>{key(1)},
      ),
      Habit(
        id: 'seed-breathe',
        name: 'Take 3 slow breaths',
        emoji: '🧘',
      ),
    ];
  }
}
