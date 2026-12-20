import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required Set<int> weekdays,
    this.cue = '',
  }) : weekdays = Set<int>.unmodifiable(weekdays);

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Set<int> weekdays;
  final String cue;

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  String get scheduleLabel => describeWeekdays(weekdays);

  Habit copyWith({
    String? name,
    IconData? icon,
    Color? color,
    Set<int>? weekdays,
    String? cue,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      weekdays: weekdays ?? this.weekdays,
      cue: cue ?? this.cue,
    );
  }
}

@immutable
class DeletedHabit {
  const DeletedHabit({
    required this.habit,
    required this.index,
    required this.completedDates,
  });

  final Habit habit;
  final int index;
  final Set<String> completedDates;
}
