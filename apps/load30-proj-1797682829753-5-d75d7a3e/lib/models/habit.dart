import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
    DateTime? createdAt,
  })  : completedDays = completedDays ?? <String>{},
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> completedDays;
  final DateTime createdAt;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  static String dayKey(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String dayOfMonth = day.day.toString().padLeft(2, '0');
    return '${day.year.toString().padLeft(4, '0')}-$month-$dayOfMonth';
  }

  static DateTime? parseDayKey(String key) {
    final List<String> parts = key.split('-');
    if (parts.length != 3) {
      return null;
    }
    final int? year = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime(year, month, day);
  }
}
