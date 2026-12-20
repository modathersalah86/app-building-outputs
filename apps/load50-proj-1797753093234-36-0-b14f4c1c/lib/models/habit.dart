class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
}

class DayStat {
  const DayStat({
    required this.date,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final int done;
  final int total;
  final bool isToday;

  double get progress => total == 0 ? 0 : done / total;
}
