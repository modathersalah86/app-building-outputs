class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime previousDay(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int currentStreak([DateTime? reference]) {
    var day = startOfDay(reference ?? DateTime.now());
    if (!isCompletedOn(day)) {
      day = previousDay(day);
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak += 1;
      day = previousDay(day);
    }
    return streak;
  }
}
