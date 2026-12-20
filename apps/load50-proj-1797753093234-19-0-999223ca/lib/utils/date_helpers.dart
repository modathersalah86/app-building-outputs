const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShortNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayInitials = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> monthNames = <String>[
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

const List<String> monthShortNames = <String>[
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

const Set<int> allWeekdays = <int>{
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
  DateTime.saturday,
  DateTime.sunday,
};

const Set<int> weekdaySet = <int>{
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
};

const Set<int> weekendSet = <int>{DateTime.saturday, DateTime.sunday};

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

DateTime startOfWeek(DateTime value) =>
    addDays(dateOnly(value), -(value.weekday - DateTime.monday));

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime value) {
  final String year = value.year.toString().padLeft(4, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String weekdayName(int weekday) => weekdayNames[weekday - 1];

String weekdayShort(int weekday) => weekdayShortNames[weekday - 1];

String weekdayInitial(int weekday) => weekdayInitials[weekday - 1];

String monthName(int month) => monthNames[month - 1];

String monthShort(int month) => monthShortNames[month - 1];

String formatDayMonthYear(DateTime value) =>
    '${value.day} ${monthName(value.month)} ${value.year}';

String formatLongDate(DateTime value) =>
    '${weekdayName(value.weekday)}, ${formatDayMonthYear(value)}';

String formatMonthYear(DateTime value) =>
    '${monthName(value.month)} ${value.year}';

String weekSpanLabel(DateTime weekStart) {
  final DateTime weekEnd = addDays(weekStart, 6);
  if (weekStart.year == weekEnd.year && weekStart.month == weekEnd.month) {
    return formatMonthYear(weekStart);
  }
  return '${monthShort(weekStart.month)} – ${monthShort(weekEnd.month)} ${weekEnd.year}';
}

String describeWeekdays(Set<int> weekdays) {
  final List<int> sorted = weekdays.toList()..sort();
  if (sorted.length == 7) {
    return 'Every day';
  }
  if (sorted.length == 5 &&
      sorted.every((int day) => weekdaySet.contains(day))) {
    return 'Weekdays';
  }
  if (sorted.length == 2 &&
      sorted.every((int day) => weekendSet.contains(day))) {
    return 'Weekends';
  }
  if (sorted.isEmpty) {
    return 'No days';
  }
  final List<String> parts = <String>[];
  int runStart = 0;
  for (int index = 1; index <= sorted.length; index++) {
    final bool endOfRun =
        index == sorted.length || sorted[index] != sorted[index - 1] + 1;
    if (!endOfRun) {
      continue;
    }
    if (index - runStart >= 3) {
      parts.add(
        '${weekdayShort(sorted[runStart])} to ${weekdayShort(sorted[index - 1])}',
      );
    } else {
      parts.addAll(
        sorted.sublist(runStart, index).map(weekdayShort),
      );
    }
    runStart = index;
  }
  return parts.join(', ');
}
