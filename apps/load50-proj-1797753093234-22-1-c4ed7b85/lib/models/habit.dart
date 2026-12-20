import 'package:flutter/foundation.dart';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final value = dateOnly(date);
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-$month-$day';
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String> completedDays = const <String>{},
  }) : _completedDays = <String>{...completedDays};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> _completedDays;

  Set<String> get completedDays => Set<String>.unmodifiable(_completedDays);

  bool isDoneOn(DateTime date) => _completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!_completedDays.remove(key)) {
      _completedDays.add(key);
    }
  }

  int completionsInRange(DateTime end, {int days = 7}) {
    final last = dateOnly(end);
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (isDoneOn(last.subtract(Duration(days: offset)))) {
        count++;
      }
    }
    return count;
  }

  int streakOn(DateTime date) {
    var cursor = dateOnly(date);
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({String? name, String? emoji}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      createdAt: createdAt,
      completedDays: _completedDays,
    );
  }
}
