const List<String> _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String weekdayName(int weekday) => _weekdays[(weekday - 1) % 7];

String monthName(int month) => _months[(month - 1) % 12];

String hourLabel(int hour) {
  final normalized = hour % 24;
  if (normalized == 0) return '12 ص';
  if (normalized < 12) return '$normalized ص';
  if (normalized == 12) return '12 م';
  return '${normalized - 12} م';
}

String citiesCountLabel(int count) {
  if (count == 1) return 'مدينة واحدة';
  if (count == 2) return 'مدينتان';
  if (count >= 3 && count <= 10) return '$count مدن';
  return '$count مدينة';
}
