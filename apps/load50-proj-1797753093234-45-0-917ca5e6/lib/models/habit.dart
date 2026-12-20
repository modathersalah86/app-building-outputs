import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening }

extension DayPartX on DayPart {
  String get label => switch (this) {
        DayPart.morning => 'Morning',
        DayPart.afternoon => 'Afternoon',
        DayPart.evening => 'Evening',
      };

  IconData get icon => switch (this) {
        DayPart.morning => Icons.wb_twilight,
        DayPart.afternoon => Icons.wb_sunny_outlined,
        DayPart.evening => Icons.nights_stay_outlined,
      };
}

enum HabitTone { indigo, ocean, berry, forest, honey, rose }

extension HabitToneX on HabitTone {
  String get label => switch (this) {
        HabitTone.indigo => 'Indigo',
        HabitTone.ocean => 'Ocean',
        HabitTone.berry => 'Berry',
        HabitTone.forest => 'Forest',
        HabitTone.honey => 'Honey',
        HabitTone.rose => 'Rose',
      };
}

@immutable
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.tone,
    required this.dayPart,
  });

  final String name;
  final IconData icon;
  final HabitTone tone;
  final DayPart dayPart;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
    required this.dayPart,
    required this.createdAt,
    this.isActive = true,
    this.completedKeys = const <String>{},
  });

  final String id;
  final String name;
  final IconData icon;
  final HabitTone tone;
  final DayPart dayPart;
  final DateTime createdAt;
  final bool isActive;
  final Set<String> completedKeys;

  bool get isPaused => !isActive;

  bool isCompletedOn(DateTime date) => completedKeys.contains(dateKey(date));

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    final limit = dateOnly(today);
    final days = completedKeys
        .map(parseDateKey)
        .where((day) => !day.isAfter(limit))
        .toList()
      ..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      if (previous != null && day == addDays(previous, 1)) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }

  int completionsInLastDays(DateTime today, int days) {
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (isCompletedOn(addDays(today, -offset))) {
        count++;
      }
    }
    return count;
  }

  double completionRateInLastDays(DateTime today, int days) {
    if (days <= 0) {
      return 0;
    }
    return completionsInLastDays(today, days) / days;
  }

  Habit copyWith({
    String? name,
    IconData? icon,
    HabitTone? tone,
    DayPart? dayPart,
    bool? isActive,
    Set<String>? completedKeys,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      tone: tone ?? this.tone,
      dayPart: dayPart ?? this.dayPart,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
      completedKeys: completedKeys == null
          ? this.completedKeys
          : Set<String>.unmodifiable(completedKeys),
    );
  }
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) {
    return DateTime(1970);
  }
  return DateTime(
    int.tryParse(parts[0]) ?? 1970,
    int.tryParse(parts[1]) ?? 1,
    int.tryParse(parts[2]) ?? 1,
  );
}
