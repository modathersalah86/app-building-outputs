String formatMoney(double amount) {
  final isNegative = amount < 0;
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final whole = parts.first;
  final buffer = StringBuffer();

  for (var index = 0; index < whole.length; index++) {
    if (index > 0 && (whole.length - index) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[index]);
  }

  return '${isNegative ? '-' : ''}\$${buffer.toString()}.${parts.last}';
}

String formatExpenseDate(DateTime date) {
  const months = [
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
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final thatDay = DateTime(date.year, date.month, date.day);
  final difference = today.difference(thatDay).inDays;

  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  if (date.year == now.year) {
    return '${months[date.month - 1]} ${date.day}';
  }
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
