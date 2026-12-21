import '../util/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? doneDates,
  }) : doneDates = doneDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> doneDates;

  bool isDone(DateTime day) => doneDates.contains(dateKey(day));

  void toggle(DateTime day) {
    final String key = dateKey(day);
    if (!doneDates.add(key)) {
      doneDates.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    DateTime cursor = dayOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!isDone(cursor)) {
        return 0;
      }
    }
    int streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
