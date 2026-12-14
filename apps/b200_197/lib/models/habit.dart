import 'package:flutter/foundation.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<DateTime> completedDates = const <DateTime>{},
  }) : completedDates = Set<DateTime>.unmodifiable(
          completedDates.map(dateOnly),
        );

  final String id;
  final String name;
  final String emoji;
  final Set<DateTime> completedDates;

  bool isCompletedOn(DateTime day) => completedDates.contains(dateOnly(day));

  int get totalCheckIns => completedDates.length;

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!completedDates.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (completedDates.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  Habit toggledOn(DateTime day) {
    final target = dateOnly(day);
    final next = Set<DateTime>.of(completedDates);
    if (!next.remove(target)) {
      next.add(target);
    }
    return copyWith(completedDates: next);
  }

  Habit copyWith({
    String? name,
    String? emoji,
    Set<DateTime>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
