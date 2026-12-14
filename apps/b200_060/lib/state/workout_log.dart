import 'package:flutter/foundation.dart';

import '../models/exercise.dart';

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 1;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get exerciseCount => _exercises.length;

  int get totalSets => _exercises.fold(0, (total, exercise) => total + exercise.sets);

  int get completedSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.completedCount);

  int get totalReps =>
      _exercises.fold(0, (total, exercise) => total + exercise.sets * exercise.reps);

  double get totalVolume =>
      _exercises.fold(0, (total, exercise) => total + exercise.plannedVolume);

  Exercise? findById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }
    return null;
  }

  void addExercise(ExerciseDraft draft) {
    _exercises.add(
      Exercise(
        id: 'ex-${_nextId++}',
        name: draft.name,
        sets: draft.sets,
        reps: draft.reps,
        weight: draft.weight,
      ),
    );
    notifyListeners();
  }

  void updateExercise(String id, ExerciseDraft draft) {
    final exercise = findById(id);
    if (exercise == null) {
      return;
    }
    exercise
      ..name = draft.name
      ..sets = draft.sets
      ..reps = draft.reps
      ..weight = draft.weight;
    exercise.trimCompletion();
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void toggleSet(String id, int index) {
    final exercise = findById(id);
    if (exercise == null || index < 0 || index >= exercise.sets) {
      return;
    }
    if (!exercise.completedSets.add(index)) {
      exercise.completedSets.remove(index);
    }
    notifyListeners();
  }

  void addSet(String id) {
    final exercise = findById(id);
    if (exercise == null) {
      return;
    }
    exercise.sets += 1;
    notifyListeners();
  }

  void removeSet(String id) {
    final exercise = findById(id);
    if (exercise == null || exercise.sets <= 1) {
      return;
    }
    exercise.sets -= 1;
    exercise.trimCompletion();
    notifyListeners();
  }

  void clearCompleted(String id) {
    final exercise = findById(id);
    if (exercise == null) {
      return;
    }
    exercise.completedSets.clear();
    notifyListeners();
  }
}
