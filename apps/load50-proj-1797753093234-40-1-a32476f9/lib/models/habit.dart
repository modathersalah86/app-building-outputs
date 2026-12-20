import 'dart:ui';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime daysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Iterable<DateTime> completedDays = const [],
  }) : _completedDays = {for (final day in completedDays) dateOnly(day)};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<DateTime> _completedDays;

  Set<DateTime> get completedDays => Set.unmodifiable(_completedDays);

  bool isCompletedOn(DateTime day) => _completedDays.contains(dateOnly(day));

  void toggle(DateTime day) {
    final normalized = dateOnly(day);
    if (!_completedDays.remove(normalized)) {
      _completedDays.add(normalized);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = daysBefore(cursor, 1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak += 1;
      cursor = daysBefore(cursor, 1);
    }
    return streak;
  }

  int completionsInLast(DateTime today, int days) {
    var count = 0;
    for (var i = 0; i < days; i += 1) {
      if (isCompletedOn(daysBefore(today, i))) {
        count += 1;
      }
    }
    return count;
  }
}
