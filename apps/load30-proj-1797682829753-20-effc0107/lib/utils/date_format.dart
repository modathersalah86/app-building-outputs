const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsShort = [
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

String longDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${date.day} ${_monthsShort[date.month - 1]}';

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String weekdayInitial(DateTime date) => _weekdaysShort[date.weekday - 1][0];
