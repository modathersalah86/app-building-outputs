import '../utils/date_helpers.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final int colorIndex;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) {
    return completedDates.contains(dayKey(date));
  }

  bool toggle(DateTime date) {
    final key = dayKey(date);
    if (completedDates.remove(key)) {
      return false;
    }
    completedDates.add(key);
    return true;
  }
}
