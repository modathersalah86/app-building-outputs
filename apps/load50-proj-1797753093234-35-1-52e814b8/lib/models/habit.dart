import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final int id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completions;

  bool isCompletedOn(DateTime day) => completions.contains(dateKey(day));

  int streakOn(DateTime day) {
    var cursor = dateOnly(day);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }
}
