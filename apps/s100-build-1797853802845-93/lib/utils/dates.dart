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

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

String dayKey(DateTime value) {
  final DateTime day = dateOnly(value);
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

String prettyDate(DateTime value) {
  final DateTime day = dateOnly(value);
  return '${_weekdayNames[day.weekday - 1]}, ${_monthNames[day.month - 1]} ${day.day}';
}

String shortDate(DateTime value) {
  final DateTime day = dateOnly(value);
  return '${_monthNames[day.month - 1]} ${day.day}';
}

String weekdayShort(DateTime value) => _weekdayShort[dateOnly(value).weekday - 1];

String weekdayLetter(DateTime value) =>
    _weekdayShort[dateOnly(value).weekday - 1].substring(0, 1);
