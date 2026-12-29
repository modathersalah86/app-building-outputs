const String _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';
const String _extendedArabicDigits = '۰۱۲۳۴۵۶۷۸۹';

String _toLatinDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final arabicIndex = _arabicIndicDigits.indexOf(char);
    if (arabicIndex >= 0) {
      buffer.write(arabicIndex);
      continue;
    }
    final extendedIndex = _extendedArabicDigits.indexOf(char);
    if (extendedIndex >= 0) {
      buffer.write(extendedIndex);
      continue;
    }
    buffer.write(char);
  }
  return buffer.toString();
}

String _withThousands(String digits) {
  return digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
}

String formatNumber(num value) {
  final isWhole = (value - value.roundToDouble()).abs() < 0.005;
  final fixed = isWhole ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final grouped = _withThousands(parts.first);
  return parts.length > 1 ? '$grouped.${parts[1]}' : grouped;
}

String formatEGP(num amount) => '${formatNumber(amount)} ج.م';

String priceToInput(double price) {
  final isWhole = (price - price.roundToDouble()).abs() < 0.005;
  return isWhole ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
}

double? parsePriceInput(String raw) {
  var cleaned = _toLatinDigits(raw.trim());
  cleaned = cleaned
      .replaceAll('٬', '')
      .replaceAll('،', '')
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .replaceAll('٫', '.');
  if (cleaned.isEmpty) {
    return null;
  }
  final value = double.tryParse(cleaned);
  if (value == null || !value.isFinite) {
    return null;
  }
  return value;
}

String _two(int value) => value.toString().padLeft(2, '0');

String formatDateTime(DateTime value) {
  return '${_two(value.day)}/${_two(value.month)}/${value.year}، '
      '${_two(value.hour)}:${_two(value.minute)}';
}

bool isHttpsUrl(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) {
    return false;
  }
  final uri = Uri.tryParse(trimmed);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.contains('.') &&
      !trimmed.contains(' ');
}

String initialOf(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return 'م';
  }
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}
