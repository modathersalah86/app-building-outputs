const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayInitial = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> _monthShort = <String>[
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

String weekdayShort(DateTime day) => _weekdayShort[day.weekday - 1];

String weekdayInitial(DateTime day) => _weekdayInitial[day.weekday - 1];

String shortDate(DateTime day) =>
    '${weekdayShort(day)}, ${_monthShort[day.month - 1]} ${day.day}';

String dayNumber(DateTime day) => '${day.day}';
