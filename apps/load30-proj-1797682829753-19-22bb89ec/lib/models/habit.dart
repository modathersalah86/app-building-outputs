import 'dart:math' as math;

String dateKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? completions,
  }) : _completions = completions ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final Set<String> _completions;

  Set<String> get completions => Set<String>.unmodifiable(_completions);

  bool isDoneOn(DateTime day) => _completions.contains(dateKey(day));

  void toggle(DateTime day) {
    final String key = dateKey(day);
    if (!_completions.remove(key)) {
      _completions.add(key);
    }
  }

  int streakFor(DateTime today) {
    var day = dateOnly(today);
    if (!isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(day)) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    if (_completions.isEmpty) {
      return 0;
    }
    final List<DateTime> dates =
        _completions.map(DateTime.parse).toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < dates.length; i++) {
      final int gap = dates[i].difference(dates[i - 1]).inDays;
      if (gap == 1) {
        current += 1;
        best = math.max(best, current);
      } else if (gap > 1) {
        current = 1;
      }
    }
    return best;
  }
}
