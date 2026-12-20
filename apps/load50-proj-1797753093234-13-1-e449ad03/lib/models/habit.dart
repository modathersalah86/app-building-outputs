const List<int> habitPalette = <int>[
  0xFF3F6B50,
  0xFF46657A,
  0xFF7A5B3A,
  0xFF6A5A8C,
  0xFF8C5A5A,
  0xFF4F7A6B,
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final DateTime createdAt;
  final Set<String> completedDates;
}
