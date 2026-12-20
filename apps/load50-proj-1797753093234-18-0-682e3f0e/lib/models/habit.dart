/// Normalizes a date to a UTC midnight key so day math is stable across DST.
DateTime dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<DateTime>? completedDays,
  }) : _completedDays = completedDays ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  final Set<DateTime> _completedDays;

  Set<DateTime> get completedDays => Set.unmodifiable(_completedDays);

  int get totalCompletions => _completedDays.length;

  bool isCompletedOn(DateTime day) => _completedDays.contains(dateOnly(day));

  void markCompleted(DateTime day) {
    _completedDays.add(dateOnly(day));
  }

  bool toggle(DateTime day) {
    final key = dateOnly(day);
    if (_completedDays.remove(key)) {
      return false;
    }
    _completedDays.add(key);
    return true;
  }

  /// Counts consecutive completed days ending today, or yesterday when today
  /// has not been checked in yet.
  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!_completedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (_completedDays.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestStreak() {
    if (_completedDays.isEmpty) {
      return 0;
    }
    final sorted = _completedDays.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i += 1) {
      final gap = sorted[i].difference(sorted[i - 1]).inDays;
      if (gap == 1) {
        run += 1;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }
}
