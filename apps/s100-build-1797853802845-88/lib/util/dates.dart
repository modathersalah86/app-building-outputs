const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayLong = <String>[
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

String dateKey(DateTime day) {
  final String year = day.year.toString().padLeft(4, '0');
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '$year-$month-$date';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

DateTime dayOnly(DateTime day) => DateTime(day.year, day.month, day.day);

String weekdayShort(DateTime day) => _weekdayShort[day.weekday - 1];

String friendlyDate(DateTime day) {
  final String weekday = _weekdayLong[day.weekday - 1];
  final String month = _monthNames[day.month - 1];
  return '$weekday, $month ${day.day}';
}
