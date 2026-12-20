const List<String> _weekdayNames = <String>[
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

const List<String> _weekdayInitials = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String _twoDigits(int value) => value.toString().padLeft(2, '0');

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime previousDay(DateTime value) =>
    DateTime(value.year, value.month, value.day - 1);

String dateKey(DateTime value) =>
    '${value.year}-${_twoDigits(value.month)}-${_twoDigits(value.day)}';

String formatLongDate(DateTime value) =>
    '${_weekdayNames[value.weekday - 1]}, ${_monthNames[value.month - 1]} ${value.day}';

String weekdayInitial(DateTime value) => _weekdayInitials[value.weekday - 1];
