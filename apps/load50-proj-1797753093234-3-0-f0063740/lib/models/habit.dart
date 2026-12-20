import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

/// The part of the day a habit belongs to. Used for ordering the checklist
/// and for the small cue shown on every habit.
enum HabitTime {
  morning('Morning', Icons.wb_sunny_outlined, 0),
  afternoon('Afternoon', Icons.wb_twilight_rounded, 1),
  evening('Evening', Icons.nights_stay_outlined, 2),
  anytime('Anytime', Icons.schedule_rounded, 3);

  const HabitTime(this.label, this.icon, this.order);

  final String label;
  final IconData icon;
  final int order;
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.timeOfDay,
    required Set<int> weekdays,
    required DateTime createdOn,
    Set<DateTime> completions = const <DateTime>{},
  })  : weekdays = Set<int>.unmodifiable(weekdays),
        completions = Set<DateTime>.unmodifiable(
          completions.map(dateOnly),
        ),
        createdOn = dateOnly(createdOn);

  final String id;
  final String name;
  final String emoji;
  final HabitTime timeOfDay;

  /// Weekdays using [DateTime]'s numbering: 1 (Monday) through 7 (Sunday).
  final Set<int> weekdays;
  final DateTime createdOn;

  /// Local midnights on which this habit was completed.
  final Set<DateTime> completions;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  bool isCompletedOn(DateTime day) => completions.contains(dateOnly(day));

  String get scheduleLabel {
    if (weekdays.length == 7) {
      return 'Every day';
    }
    if (weekdays.length == 5 &&
        weekdays.containsAll(const <int>[1, 2, 3, 4, 5])) {
      return 'Weekdays';
    }
    if (weekdays.length == 2 && weekdays.containsAll(const <int>[6, 7])) {
      return 'Weekends';
    }
    final sorted = weekdays.toList()..sort();
    return sorted.map((day) => weekdayShortNames[day - 1]).join(', ');
  }

  /// The run of scheduled days completed up to today. Today does not break a
  /// streak until it is over, so an unchecked habit still shows yesterday's
  /// streak while the day is in progress.
  int currentStreak(DateTime today) {
    final day = dateOnly(today);
    var cursor = day;
    if (isScheduledOn(cursor) && !isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }

    var streak = 0;
    for (var i = 0; i < 3660; i++) {
      if (isScheduledOn(cursor)) {
        if (!isCompletedOn(cursor)) {
          break;
        }
        streak++;
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    final end = dateOnly(today);
    var start = createdOn;
    for (final completion in completions) {
      if (completion.isBefore(start)) {
        start = completion;
      }
    }
    if (start.isAfter(end)) {
      return 0;
    }

    var best = 0;
    var running = 0;
    var cursor = start;
    while (!cursor.isAfter(end)) {
      if (isScheduledOn(cursor)) {
        if (isCompletedOn(cursor)) {
          running++;
          if (running > best) {
            best = running;
          }
        } else {
          running = 0;
        }
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  Habit copyWith({
    String? name,
    String? emoji,
    HabitTime? timeOfDay,
    Set<int>? weekdays,
    DateTime? createdOn,
    Set<DateTime>? completions,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      weekdays: weekdays ?? this.weekdays,
      createdOn: createdOn ?? this.createdOn,
      completions: completions ?? this.completions,
    );
  }
}
