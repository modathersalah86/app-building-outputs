const List<String> _months = <String>[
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

String formatEdited(DateTime time) {
  final now = DateTime.now();
  final difference = now.difference(time);
  if (difference.isNegative || difference.inSeconds < 60) {
    return 'Edited just now';
  }
  if (difference.inMinutes < 60) {
    return 'Edited ${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return 'Edited ${difference.inHours} hr ago';
  }
  if (difference.inDays == 1) {
    return 'Edited yesterday';
  }
  if (difference.inDays < 7) {
    return 'Edited ${difference.inDays} days ago';
  }
  if (time.year == now.year) {
    return 'Edited ${_months[time.month - 1]} ${time.day}';
  }
  return 'Edited ${_months[time.month - 1]} ${time.day}, ${time.year}';
}
