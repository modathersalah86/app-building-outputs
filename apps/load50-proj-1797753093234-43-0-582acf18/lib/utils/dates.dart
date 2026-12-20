const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

String weekdayLong(DateTime date) => _weekdays[date.weekday - 1];

String weekdayShort(DateTime date) => weekdayLong(date).substring(0, 3);

String formatLongDate(DateTime date) =>
    '${weekdayLong(date)}, ${_months[date.month - 1]} ${date.day}';

String formatDayLabel(DateTime date) =>
    '${weekdayShort(date)} ${_months[date.month - 1].substring(0, 3)} ${date.day}';
