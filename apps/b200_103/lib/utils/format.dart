const List<String> _months = [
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

String money(double value) => '\$${value.toStringAsFixed(2)}';

String formatDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

String pluralize(int count, String singular) =>
    '$count $singular${count == 1 ? '' : 's'}';
