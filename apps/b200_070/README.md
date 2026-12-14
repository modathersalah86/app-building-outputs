# Workout Log

A compact Flutter workout tracker for logging exercises, sets, and reps.
Each exercise keeps its own list of sets with reps and optional weight, and the
home screen summarises total exercises, sets, reps, and lifted volume.
All state lives in memory (`WorkoutLog` / `ChangeNotifier`), so data resets when
the app restarts. Material 3 styling follows the system light/dark theme.

## Run

```sh
flutter pub get
flutter run
```
