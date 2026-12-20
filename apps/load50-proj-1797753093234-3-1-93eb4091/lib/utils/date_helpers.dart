const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayNarrowNames = [
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

const List<String> _monthShortNames = [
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

const List<String> _monthLongNames = [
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

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatWeekdayShort(DateTime date) =>
    _weekdayShortNames[date.weekday - 1];

String formatWeekdayNarrow(DateTime date) =>
    _weekdayNarrowNames[date.weekday - 1];

String formatWeekdayLong(DateTime date) => _weekdayNames[date.weekday - 1];

String formatMonthShort(DateTime date) =>
    _monthShortNames[date.month - 1];

String formatMonthLong(DateTime date) => _monthLongNames[date.month - 1];

String formatFullDate(DateTime date) =>
    '${formatWeekdayLong(date)}, ${formatMonthLong(date)} ${date.day}';

String formatShortDate(DateTime date) =>
    '${formatMonthShort(date)} ${date.day}';

String formatCompactDate(DateTime date) =>
    '${formatWeekdayShort(date)}, ${formatShortDate(date)}';

int daysBetween(DateTime from, DateTime to) {
  final start = dateOnly(from);
  final end = dateOnly(to);
  final startUtc = DateTime.utc(start.year, start.month, start.day);
  final endUtc = DateTime.utc(end.year, end.month, end.day);
  return endUtc.difference(startUtc).inDays;
}
