import 'package:flutter/material.dart';

/// Central Material 3 theme for the app.
///
/// A calm tonal green palette is used for the primary color and a dedicated
/// semantic green is used for completed states. Completion is always paired
/// with a check icon so color is never the only signal.
class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF2F6B4F);
  static const Color _successLight = Color(0xFF2E7D32);
  static const Color _successDark = Color(0xFF8BD79C);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        centerTitle: false,
        scrolledUnderElevation: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  /// Semantic color for a completed habit in the current brightness.
  static Color success(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? _successDark
        : _successLight;
  }

  /// A high contrast color that sits on top of [success].
  static Color onSuccess(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
  }
}
