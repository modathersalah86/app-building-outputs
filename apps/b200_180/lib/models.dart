class ExerciseSet {
  ExerciseSet({required this.reps, required this.weight});

  int reps;
  double weight;
  bool completed = false;
}

class Exercise {
  Exercise({required this.id, required this.name, List<ExerciseSet>? sets})
      : sets = sets ?? <ExerciseSet>[];

  final String id;
  String name;
  final List<ExerciseSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume =>
      sets.fold(0.0, (sum, set) => sum + set.reps * set.weight);
}

class Workout {
  Workout({
    required this.id,
    required this.name,
    required this.startedAt,
    this.finishedAt,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? <Exercise>[];

  final String id;
  String name;
  final DateTime startedAt;
  DateTime? finishedAt;
  final List<Exercise> exercises;

  bool get isFinished => finishedAt != null;

  int get exerciseCount => exercises.length;

  int get totalSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  int get totalReps =>
      exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);
}
