String dateKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

DateTime dayOnly(DateTime day) => DateTime(day.year, day.month, day.day);

List<DateTime> lastNDays(DateTime end, int n) {
  final last = dayOnly(end);
  return List<DateTime>.generate(
    n,
    (i) => last.subtract(Duration(days: n - 1 - i)),
  );
}

const List<String> weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String shortWeekday(DateTime day) => weekdayShort[day.weekday - 1];
