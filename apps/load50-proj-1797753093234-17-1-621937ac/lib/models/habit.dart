String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime previousDay(DateTime date) =>
    DateTime(date.year, date.month, date.day - 1);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdOn,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdOn;
  final Set<String> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(dateKey(date));

  void toggleOn(DateTime date) {
    final key = dateKey(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int get totalCheckIns => completedDays.length;

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = previousDay(cursor);
      if (!isDoneOn(cursor)) {
        return 0;
      }
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = previousDay(cursor);
    }
    return streak;
  }
}
