String dayKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-$month-$date';
}

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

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

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int get totalCompletions => completedDays.length;

  int streakEndingOn(DateTime today) {
    var day = dateOnly(today);
    if (!isDone(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var streak = 0;
    while (isDone(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }
}
