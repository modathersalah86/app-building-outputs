import 'package:flutter/foundation.dart';

/// A single set performed during an exercise.
class WorkoutSet {
  WorkoutSet({required this.reps, required this.weight});

  final int reps;
  final double weight;

  double get volume => reps * weight;
}

/// A logged exercise with an ordered list of sets.
class ExerciseLog {
  ExerciseLog({required this.id, required this.name, List<WorkoutSet>? sets})
    : sets = sets ?? <WorkoutSet>[];

  final int id;
  final String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (total, set) => total + set.reps);

  double get volume => sets.fold(0, (total, set) => total + set.volume);
}

/// In-memory workout log. Notifies listeners whenever data changes.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog.seeded() {
    _exercises.addAll(<ExerciseLog>[
      ExerciseLog(
        id: _nextExerciseId++,
        name: 'Bench Press',
        sets: <WorkoutSet>[
          WorkoutSet(reps: 10, weight: 60),
          WorkoutSet(reps: 8, weight: 70),
          WorkoutSet(reps: 6, weight: 75),
        ],
      ),
      ExerciseLog(
        id: _nextExerciseId++,
        name: 'Back Squat',
        sets: <WorkoutSet>[
          WorkoutSet(reps: 8, weight: 80),
          WorkoutSet(reps: 8, weight: 90),
        ],
      ),
      ExerciseLog(
        id: _nextExerciseId++,
        name: 'Deadlift',
        sets: <WorkoutSet>[WorkoutSet(reps: 5, weight: 100)],
      ),
    ]);
  }

  final List<ExerciseLog> _exercises = <ExerciseLog>[];
  int _nextExerciseId = 0;

  List<ExerciseLog> get exercises => List<ExerciseLog>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get exerciseCount => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (total, exercise) => total + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0, (total, exercise) => total + exercise.volume);

  /// Adds a new exercise, ignoring blank names.
  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _exercises.add(ExerciseLog(id: _nextExerciseId++, name: trimmed));
    notifyListeners();
  }

  void removeExercise(ExerciseLog exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  /// Records a set for [exercise] when reps are positive.
  void addSet(ExerciseLog exercise, int reps, double weight) {
    if (reps <= 0 || weight < 0) {
      return;
    }
    exercise.sets.add(WorkoutSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void removeSet(ExerciseLog exercise, WorkoutSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }

  /// Clears the log entirely.
  void clear() {
    _exercises.clear();
    notifyListeners();
  }
}
