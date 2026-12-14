class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
  });

  final String id;
  String name;
  int sets;
  int reps;
  double weight;
  final Set<int> completedSets = <int>{};

  int get completedCount => completedSets.length;

  bool get isComplete => sets > 0 && completedSets.length >= sets;

  double get plannedVolume => sets * reps * weight;

  void trimCompletion() {
    completedSets.removeWhere((index) => index < 0 || index >= sets);
  }
}

class ExerciseDraft {
  const ExerciseDraft({
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
  });

  final String name;
  final int sets;
  final int reps;
  final double weight;
}
