import 'package:flutter/foundation.dart';

/// A single set of an exercise: a weight lifted for a number of reps.
class WorkoutSet {
  WorkoutSet({
    required this.weight,
    required this.reps,
    this.completed = false,
  });

  final double weight;
  final int reps;
  bool completed;

  /// Volume counts only once the set has been completed.
  double get volume => completed ? weight * reps : 0;

  /// Volume the set would contribute if it were completed.
  double get potentialVolume => weight * reps;
}

/// A named exercise made up of one or more sets.
class Exercise {
  Exercise({required this.name, required this.sets});

  final String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume =>
      sets.fold(0, (double sum, set) => sum + set.volume);

  double get potentialVolume =>
      sets.fold(0, (double sum, set) => sum + set.potentialVolume);
}

/// In-memory store for the whole workout session.
class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  int get totalExercises => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);

  void addExercise(Exercise exercise) {
    _exercises.add(exercise);
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void toggleSet(Exercise exercise, WorkoutSet set) {
    set.completed = !set.completed;
    notifyListeners();
  }

  void clear() {
    _exercises.clear();
    notifyListeners();
  }
}
