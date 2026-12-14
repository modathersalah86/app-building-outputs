/// Core data types for the workout log.

/// A single set of an exercise.
class WorkoutSet {
  const WorkoutSet({required this.reps, this.weightKg = 0});

  final int reps;
  final double weightKg;

  /// Total weight moved for this set (reps x weight).
  double get volume => reps * weightKg;
}

/// An exercise performed during a workout, made up of one or more sets.
class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
      : sets = List<WorkoutSet>.of(sets ?? const <WorkoutSet>[]);

  final String id;
  String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold<int>(0, (sum, set) => sum + set.reps);

  double get totalVolume =>
      sets.fold<double>(0, (sum, set) => sum + set.volume);

  bool get isBodyweight => sets.every((set) => set.weightKg == 0);
}
