import 'models.dart';

const List<String> kQuickExercises = <String>[
  'Bench Press',
  'Back Squat',
  'Deadlift',
  'Overhead Press',
  'Barbell Row',
  'Pull-Up',
  'Incline Press',
  'Leg Press',
  'Dumbbell Curl',
  'Lat Pulldown',
  'Triceps Pushdown',
  'Lunge',
];

const List<String> _weekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatInt(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) return weight.round().toString();
  return weight.toStringAsFixed(1);
}

String formatVolume(double volume) => formatInt(volume.round());

String plural(int count, String singular, [String? pluralForm]) =>
    count == 1 ? singular : (pluralForm ?? '${singular}s');

String formatDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

String formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}

String formatWorkoutTime(Workout workout) {
  final finishedAt = workout.finishedAt;
  if (finishedAt == null) return 'Started ${formatTime(workout.startedAt)}';
  return '${formatTime(workout.startedAt)} – ${formatTime(finishedAt)}';
}

String exerciseSummary(Exercise exercise) {
  final parts = <String>[
    '${exercise.sets.length} ${plural(exercise.sets.length, 'set')}',
    '${formatInt(exercise.totalReps)} ${plural(exercise.totalReps, 'rep')}',
  ];
  if (exercise.volume > 0) parts.add('${formatVolume(exercise.volume)} kg');
  return parts.join(' · ');
}
