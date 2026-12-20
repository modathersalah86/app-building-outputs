/// Small, dependency-free date helpers. Every date handled by the app is a
/// local midnight so that set lookups and equality checks stay predictable.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Returns a new local midnight shifted by [days]. Using the constructor
/// instead of adding a Duration keeps dates stable across daylight saving.
DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

const List<String> weekdayInitials = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S'
];

const List<String> weekdayShortNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayFullNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthShortNames = <String>[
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

String formatFullDate(DateTime date) {
  final weekday = weekdayFullNames[date.weekday - 1];
  return '$weekday, ${_monthNames[date.month - 1]} ${date.day}';
}

String formatMonthDay(DateTime date) =>
    '${_monthShortNames[date.month - 1]} ${date.day}';

String formatShortWeekday(DateTime date) => weekdayShortNames[date.weekday - 1];
