/// A single habit and the days it was completed on.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;

  /// Date keys in `yyyy-MM-dd` form.
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void setDone(DateTime day, bool done) {
    if (done) {
      completedDays.add(dayKey(day));
    } else {
      completedDays.remove(dayKey(day));
    }
  }
}

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
