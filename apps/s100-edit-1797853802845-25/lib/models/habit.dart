import 'date_utils.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.paletteIndex,
    required this.createdAt,
    Set<String>? completed,
  }) : completed = completed ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int paletteIndex;
  final DateTime createdAt;
  final Set<String> completed;

  bool isDone(DateTime day) => completed.contains(dateKey(day));

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!completed.add(key)) {
      completed.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var streak = 0;
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completedInRange(DateTime start, DateTime end) {
    var count = 0;
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (!cursor.isAfter(last)) {
      if (isDone(cursor)) count++;
      cursor = cursor.add(const Duration(days: 1));
    }
    return count;
  }
}
