import 'package:flutter/foundation.dart';

/// A single set performed for an exercise.
class WorkoutSet {
  WorkoutSet({required this.reps, this.weight = 0, this.completed = false});

  final int reps;
  final double weight;
  bool completed;

  double get volume => reps * weight;
}

/// An exercise in the current workout, made up of one or more sets.
class Exercise {
  Exercise({required this.id, required this.name, required this.sets});

  final String id;
  String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((s) => s.completed).length;
  bool get isDone => sets.isNotEmpty && sets.every((s) => s.completed);

  String get summary {
    if (sets.isEmpty) return 'No sets';
    final reps = sets.first.reps;
    final same = sets.every((s) => s.reps == reps);
    final repText = same ? '$reps reps' : 'mixed reps';
    final weight = sets.first.weight;
    final weightText = weight > 0 ? ' · ${formatWeight(weight)} kg' : '';
    return '${sets.length} sets × $repText$weightText';
  }
}

/// In-memory workout log. Holds the whole session for the app's lifetime.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _seed();
  }

  final List<Exercise> _exercises = [];
  int _nextId = 0;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get completedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSets);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, e) => sum + e.sets.fold(0.0, (a, s) => a + s.volume));

  double get completedVolume => _exercises.fold(
        0.0,
        (sum, e) => sum + e.sets.where((s) => s.completed).fold(0.0, (a, s) => a + s.volume),
      );

  double get progress => totalSets == 0 ? 0 : completedSets / totalSets;

  void toggleSet(String exerciseId, int index) {
    final exercise = _find(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets[index].completed = !exercise.sets[index].completed;
    notifyListeners();
  }

  void addExercise({
    required String name,
    required int setCount,
    required int reps,
    double weight = 0,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(
      Exercise(
        id: 'ex-${_nextId++}',
        name: trimmed,
        sets: List.generate(
          setCount.clamp(1, 20),
          (_) => WorkoutSet(reps: reps.clamp(1, 999), weight: weight),
        ),
      ),
    );
    notifyListeners();
  }

  void removeExercise(String id) {
    final before = _exercises.length;
    _exercises.removeWhere((e) => e.id == id);
    if (_exercises.length != before) notifyListeners();
  }

  void resetProgress() {
    for (final exercise in _exercises) {
      for (final set in exercise.sets) {
        set.completed = false;
      }
    }
    notifyListeners();
  }

  void clearAll() {
    if (_exercises.isEmpty) return;
    _exercises.clear();
    notifyListeners();
  }

  Exercise? _find(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void _seed() {
    addExercise(name: 'Bench Press', setCount: 3, reps: 10, weight: 60);
    addExercise(name: 'Back Squat', setCount: 4, reps: 8, weight: 80);
    addExercise(name: 'Pull-Up', setCount: 3, reps: 6);
  }
}

/// Formats a weight without a trailing `.0`.
String formatWeight(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(1);
}
