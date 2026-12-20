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

String longDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String weekdayInitial(DateTime date) =>
    _weekdays[date.weekday - 1].substring(0, 1);

String relativeDayLabel(DateTime date, DateTime today) {
  final difference = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(date.year, date.month, date.day))
      .inDays;
  if (difference <= 0) {
    return 'Added today';
  }
  if (difference == 1) {
    return 'Added yesterday';
  }
  if (difference < 7) {
    return 'Added $difference days ago';
  }
  final weeks = (difference / 7).floor();
  if (weeks == 1) {
    return 'Added a week ago';
  }
  return 'Added $weeks weeks ago';
}
