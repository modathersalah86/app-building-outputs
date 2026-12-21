const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> monthNames = [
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

const List<String> monthShortNames = [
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

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime value) {
  final date = dateOnly(value);
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String longDate(DateTime value) =>
    '${weekdayNames[value.weekday - 1]}, ${monthNames[value.month - 1]} ${value.day}';

String shortDate(DateTime value) =>
    '${monthShortNames[value.month - 1]} ${value.day}';

String weekdayInitial(DateTime value) => weekdayInitials[value.weekday - 1];

String weekdayShort(DateTime value) => weekdayShortNames[value.weekday - 1];

String weekdayName(DateTime value) => weekdayNames[value.weekday - 1];

String relativeDayLabel(DateTime value, DateTime today) {
  if (sameDay(value, today)) {
    return 'Today';
  }
  final yesterday = today.subtract(const Duration(days: 1));
  if (sameDay(value, yesterday)) {
    return 'Yesterday';
  }
  return longDate(value);
}

String streakLabel(int days) {
  if (days <= 0) {
    return 'No streak yet';
  }
  if (days == 1) {
    return '1 day streak';
  }
  return '$days day streak';
}
