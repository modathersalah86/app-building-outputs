import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory store for the current workout session.
///
/// All mutations notify listeners so the UI can rebuild. Nothing is persisted,
/// which keeps the MVP simple and platform-independent.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog({bool seed = true}) {
    if (seed) {
      _exercises.addAll(<Exercise>[
        Exercise(
          id: _newId(),
          name: 'Bench Press',
          sets: const <WorkoutSet>[
            WorkoutSet(reps: 10, weightKg: 60),
            WorkoutSet(reps: 8, weightKg: 70),
            WorkoutSet(reps: 6, weightKg: 80),
          ],
        ),
        Exercise(
          id: _newId(),
          name: 'Squat',
          sets: const <WorkoutSet>[
            WorkoutSet(reps: 8, weightKg: 80),
            WorkoutSet(reps: 8, weightKg: 90),
          ],
        ),
        Exercise(
          id: _newId(),
          name: 'Pull Up',
          sets: const <WorkoutSet>[
            WorkoutSet(reps: 10),
            WorkoutSet(reps: 8),
          ],
        ),
      ]);
    }
  }

  final List<Exercise> _exercises = <Exercise>[];
  int _idCounter = 0;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold<int>(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps =>
      _exercises.fold<int>(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold<double>(0, (sum, exercise) => sum + exercise.totalVolume);

  Exercise? findExercise(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  String _newId() => 'exercise-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(id: _newId(), name: trimmed));
    notifyListeners();
  }

  void removeExercise(String id) {
    final before = _exercises.length;
    _exercises.removeWhere((exercise) => exercise.id == id);
    if (_exercises.length != before) notifyListeners();
  }

  void addSet(String exerciseId, WorkoutSet set) {
    final exercise = findExercise(exerciseId);
    if (exercise == null) return;
    exercise.sets.add(set);
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = findExercise(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void reset() {
    if (_exercises.isEmpty) return;
    _exercises.clear();
    notifyListeners();
  }
}
