const List<String> _arabicDigits = <String>[
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

String arabicDigits(Object value) {
  return value.toString().replaceAllMapped(
        RegExp(r'[0-9]'),
        (Match match) => _arabicDigits[int.parse(match.group(0)!)],
      );
}

String normalizeArabic(String value) {
  return value
      .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .toLowerCase()
      .trim();
}
