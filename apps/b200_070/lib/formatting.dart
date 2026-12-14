/// Formats a weight/volume value without trailing ".0" for whole numbers.
String formatKg(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(1);
}
