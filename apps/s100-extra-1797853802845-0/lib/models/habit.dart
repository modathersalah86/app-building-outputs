import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String title;
  String emoji;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int currentStreak({DateTime? today}) {
    var cursor = dateOnly(today ?? DateTime.now());
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestStreak {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = dayNumber(days[i]) - dayNumber(days[i - 1]);
      if (gap == 1) {
        run += 1;
        if (run > best) best = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  int get totalCheckIns => completedDays.length;
}
