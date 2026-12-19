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

String longDate(DateTime date) {
  final String weekday = _weekdayNames[date.weekday - 1];
  final String month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String weekdayInitial(DateTime date) {
  const List<String> initials = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return initials[date.weekday - 1];
}

String streakText(int days) {
  if (days <= 0) {
    return 'No streak yet';
  }
  return days == 1 ? '1 day in a row' : '$days days in a row';
}
