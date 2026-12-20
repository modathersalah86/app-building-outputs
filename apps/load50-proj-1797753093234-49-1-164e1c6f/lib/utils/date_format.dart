const List<String> _weekdaysFull = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsFull = <String>[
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

String fullDate(DateTime date) =>
    '${_weekdaysFull[date.weekday - 1]}, ${_monthsFull[date.month - 1]} ${date.day}';

String shortWeekday(DateTime date) => _weekdaysShort[date.weekday - 1];
