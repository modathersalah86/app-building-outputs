DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Days since the Unix epoch, used to compare calendar days without
/// daylight-saving surprises.
int dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

const List<String> _weekdayLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayInitial = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> _monthShort = [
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

String formatLongDay(DateTime date) =>
    '${_weekdayLong[date.weekday - 1]}, ${_monthShort[date.month - 1]} ${date.day}';

String formatMonthDay(DateTime date) =>
    '${_monthShort[date.month - 1]} ${date.day}';

String weekdayInitial(DateTime date) => _weekdayInitial[date.weekday - 1];
