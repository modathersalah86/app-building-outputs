String normalizeForSearch(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String formatNoteCount(int count) {
  if (count == 0) return 'لا توجد ملاحظات';
  if (count == 1) return 'ملاحظة واحدة';
  if (count == 2) return 'ملاحظتان';
  if (count <= 10) return '$count ملاحظات';
  return '$count ملاحظة';
}

String formatRelativeDate(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = current.difference(date);
  if (diff.isNegative || diff.inMinutes < 1) return 'الآن';

  if (diff.inMinutes < 60) {
    final minutes = diff.inMinutes;
    if (minutes == 1) return 'منذ دقيقة';
    if (minutes == 2) return 'منذ دقيقتين';
    if (minutes <= 10) return 'منذ $minutes دقائق';
    return 'منذ $minutes دقيقة';
  }

  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(date.year, date.month, date.day);
  final days = today.difference(day).inDays;

  if (days == 0) return 'اليوم ${_formatTime(date)}';
  if (days == 1) return 'أمس ${_formatTime(date)}';
  if (days == 2) return 'منذ يومين';
  if (days < 7) return 'منذ $days أيام';
  return '${date.day}/${date.month}/${date.year}';
}

String _formatTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'ص' : 'م';
  return '$hour:$minute $period';
}
