const List<String> _monthNames = [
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

/// Formats a value as US dollars, e.g. `$12.50`.
String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

/// Formats a date compactly, e.g. `Dec 14, 2026`.
String formatDate(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';
