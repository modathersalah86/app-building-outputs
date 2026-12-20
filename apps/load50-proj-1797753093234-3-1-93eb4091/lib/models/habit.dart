import '../utils/date_helpers.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.cue,
    required this.colorIndex,
    required DateTime createdAt,
    Set<String>? completedDates,
  })  : createdAt = dateOnly(createdAt),
        completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  String cue;
  int colorIndex;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) =>
      completedDates.contains(dateKey(date));

  bool isEligibleOn(DateTime date) {
    final day = dateOnly(date);
    return !day.isBefore(createdAt);
  }
}
