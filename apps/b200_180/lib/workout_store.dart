import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _current = _createWorkout();
  }

  final DateTime Function() _clock;
  final List<Workout> _history = <Workout>[];
  late Workout _current;
  int _sequence = 0;

  Workout get current => _current;

  List<Workout> get history => List<Workout>.unmodifiable(_history);

  int get workoutCount => _history.length;

  int get lifetimeSets =>
      _history.fold(0, (sum, workout) => sum + workout.totalSets);

  int get lifetimeReps =>
      _history.fold(0, (sum, workout) => sum + workout.totalReps);

  double get lifetimeVolume =>
      _history.fold(0.0, (sum, workout) => sum + workout.totalVolume);

  Workout _createWorkout() =>
      Workout(id: _nextId('w'), name: 'Workout', startedAt: _clock());

  String _nextId(String prefix) => '$prefix-${_sequence++}';

  Exercise? _findExercise(String exerciseId) {
    for (final exercise in _current.exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }

  ExerciseSet? _findSet(String exerciseId, int index) {
    final exercise = _findExercise(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return null;
    }
    return exercise.sets[index];
  }

  void renameCurrent(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _current.name) return;
    _current.name = trimmed;
    notifyListeners();
  }

  void addExercise({
    required String name,
    int sets = 3,
    int reps = 10,
    double weight = 0,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final setCount = sets < 1 ? 1 : (sets > 12 ? 12 : sets);
    final repCount = reps < 1 ? 1 : (reps > 999 ? 999 : reps);
    final load = weight < 0 ? 0.0 : weight;
    _current.exercises.add(
      Exercise(
        id: _nextId('e'),
        name: trimmed,
        sets: List<ExerciseSet>.generate(
          setCount,
          (_) => ExerciseSet(reps: repCount, weight: load),
        ),
      ),
    );
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    final before = _current.exercises.length;
    _current.exercises.removeWhere((exercise) => exercise.id == exerciseId);
    if (_current.exercises.length != before) notifyListeners();
  }

  void addSet(String exerciseId) {
    final exercise = _findExercise(exerciseId);
    if (exercise == null) return;
    final previous = exercise.sets.isEmpty ? null : exercise.sets.last;
    exercise.sets.add(
      ExerciseSet(reps: previous?.reps ?? 10, weight: previous?.weight ?? 0),
    );
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = _findExercise(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void adjustReps(String exerciseId, int index, int delta) {
    final set = _findSet(exerciseId, index);
    if (set == null) return;
    var next = set.reps + delta;
    if (next < 1) next = 1;
    if (next > 999) next = 999;
    if (next == set.reps) return;
    set.reps = next;
    notifyListeners();
  }

  void adjustWeight(String exerciseId, int index, double delta) {
    final set = _findSet(exerciseId, index);
    if (set == null) return;
    var next = set.weight + delta;
    if (next < 0) next = 0;
    if (next > 1000) next = 1000;
    next = (next * 10).roundToDouble() / 10;
    if (next == set.weight) return;
    set.weight = next;
    notifyListeners();
  }

  void toggleSet(String exerciseId, int index) {
    final set = _findSet(exerciseId, index);
    if (set == null) return;
    set.completed = !set.completed;
    notifyListeners();
  }

  bool finishWorkout() {
    _current.exercises.removeWhere((exercise) => exercise.sets.isEmpty);
    if (_current.exercises.isEmpty) return false;
    _current.finishedAt = _clock();
    _history.insert(0, _current);
    _current = _createWorkout();
    notifyListeners();
    return true;
  }

  void deleteWorkout(String workoutId) {
    final before = _history.length;
    _history.removeWhere((workout) => workout.id == workoutId);
    if (_history.length != before) notifyListeners();
  }
}
