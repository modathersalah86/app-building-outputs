import '../utils/date_utils.dart';

const List<int> kHabitColorValues = [
  0xFF2F6B57,
  0xFF9A6A2F,
  0xFF5B5F9E,
  0xFF3E7B3E,
  0xFF8A4B6B,
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completedDays.remove(key)) {
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak({DateTime? today}) {
    final last = dateOnly(today ?? DateTime.now());
    var cursor = isDoneOn(last) ? last : last.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completedWithin(int days, {DateTime? end}) {
    final last = dateOnly(end ?? DateTime.now());
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(last.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }
}
