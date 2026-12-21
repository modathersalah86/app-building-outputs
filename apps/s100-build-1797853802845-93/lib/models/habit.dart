import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required DateTime createdAt,
    Set<String>? completedDays,
  })  : createdAt = dateOnly(createdAt),
        completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final String key = dayKey(day);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  void markDone(DateTime day) => completedDays.add(dayKey(day));

  int streak(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int count = 0;
    while (isDone(cursor)) {
      count += 1;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int completedInLast(DateTime today, int days) {
    int count = 0;
    for (int i = 0; i < days; i += 1) {
      if (isDone(addDays(today, -i))) {
        count += 1;
      }
    }
    return count;
  }

  List<bool> recentDays(DateTime today, int days) {
    return List<bool>.generate(
      days,
      (int index) => isDone(addDays(today, -(days - 1 - index))),
    );
  }
}
