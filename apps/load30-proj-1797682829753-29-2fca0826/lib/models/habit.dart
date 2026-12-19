import 'package:flutter/material.dart';

/// Calendar helpers. Habit dates are always stored as local midnight so that
/// day arithmetic never drifts across daylight-saving changes.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// A compact, sortable key for a calendar day (yyyyMMdd).
int dayKey(DateTime day) => day.year * 10000 + day.month * 100 + day.day;

const List<String> kWeekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> kWeekdayLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String weekdayShort(int weekday) => kWeekdayShort[weekday - 1];
String weekdayLong(int weekday) => kWeekdayLong[weekday - 1];

class HabitIconChoice {
  const HabitIconChoice(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// A small, curated set of Material icons that covers common daily habits.
const List<HabitIconChoice> kHabitIconChoices = <HabitIconChoice>[
  HabitIconChoice('Water', Icons.water_drop_outlined),
  HabitIconChoice('Read', Icons.menu_book_outlined),
  HabitIconChoice('Move', Icons.directions_run),
  HabitIconChoice('Stretch', Icons.self_improvement),
  HabitIconChoice('Sleep', Icons.bedtime_outlined),
  HabitIconChoice('Breathe', Icons.spa_outlined),
  HabitIconChoice('Eat', Icons.restaurant_outlined),
  HabitIconChoice('Tidy', Icons.cleaning_services_outlined),
  HabitIconChoice('Journal', Icons.edit_note_rounded),
  HabitIconChoice('Music', Icons.music_note_rounded),
];

IconData habitIconFor(int iconIndex) =>
    kHabitIconChoices[iconIndex % kHabitIconChoices.length].icon;

/// An immutable habit definition. Completions are encoded day keys.
class Habit {
  Habit({
    required this.id,
    required String name,
    required int iconIndex,
    required Set<int> weekdays,
    required DateTime createdAt,
    Set<int>? completions,
  })  : name = name.trim(),
        iconIndex = iconIndex % kHabitIconChoices.length,
        weekdays = Set<int>.unmodifiable(weekdays),
        createdAt = dateOnly(createdAt),
        completions = Set<int>.unmodifiable(completions ?? const <int>{});

  final int id;
  final String name;
  final int iconIndex;
  final Set<int> weekdays;
  final DateTime createdAt;
  final Set<int> completions;

  IconData get icon => habitIconFor(iconIndex);

  bool isScheduledOn(DateTime day) {
    final DateTime date = dateOnly(day);
    return !date.isBefore(createdAt) && weekdays.contains(date.weekday);
  }

  bool isCompletedOn(DateTime day) => completions.contains(dayKey(day));

  Habit copyWith({
    String? name,
    int? iconIndex,
    Set<int>? weekdays,
    Set<int>? completions,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
      completions: completions ?? this.completions,
    );
  }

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
    return <String>[
      for (var day = 1; day <= 7; day++)
        if (weekdays.contains(day)) weekdayShort(day),
    ].join(', ');
  }
}
