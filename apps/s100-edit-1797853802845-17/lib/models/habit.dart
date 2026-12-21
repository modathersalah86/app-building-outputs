/// A single habit and the days it has been completed on.
///
/// Completion history is stored as a set of calendar day keys
/// (`yyyy-MM-dd`) so that lookups are cheap and independent of the time
/// of day the habit was checked off.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDates;

  /// Stable key for the calendar day that contains [date].
  static String dayKey(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  bool isDone(DateTime date) => completedDates.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      completedDates.add(key);
    } else {
      completedDates.remove(key);
    }
  }

  bool get doneToday => isDone(DateTime.now());

  /// Consecutive completed days ending today. If today is not done yet the
  /// streak is measured up to yesterday so it is not broken mid-day.
  int currentStreak(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    var cursor = isDone(today) ? today : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInLastDays(DateTime now, int days) {
    final today = DateTime(now.year, now.month, now.day);
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(today.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }
}
