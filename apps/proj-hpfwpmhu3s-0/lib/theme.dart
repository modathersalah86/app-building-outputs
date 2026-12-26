import 'package:flutter/material.dart';

/// Near-monochrome palette with a single quiet accent (desaturated teal).
/// The accent is reserved for the primary action and the active (done) state.
class AppColors {
  const AppColors._({
    required this.background,
    required this.surface,
    required this.field,
    required this.ink,
    required this.muted,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.snackBackground,
    required this.snackForeground,
    required this.snackAction,
  });

  final Color background;
  final Color surface;
  final Color field;
  final Color ink;
  final Color muted;
  final Color divider;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color snackBackground;
  final Color snackForeground;
  final Color snackAction;

  static const AppColors light = AppColors._(
    background: Color(0xFFFAF9F7),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFF1EFEB),
    ink: Color(0xFF1F1E1B),
    muted: Color(0xFF77736C),
    divider: Color(0xFFE7E4DE),
    accent: Color(0xFF3E6B62),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFDDEAE6),
    snackBackground: Color(0xFF2B2A27),
    snackForeground: Color(0xFFF4F2EE),
    snackAction: Color(0xFFA7CDC3),
  );

  static const AppColors dark = AppColors._(
    background: Color(0xFF141312),
    surface: Color(0xFF1D1C1A),
    field: Color(0xFF262422),
    ink: Color(0xFFEDEAE5),
    muted: Color(0xFF9C978F),
    divider: Color(0xFF2D2B28),
    accent: Color(0xFF97BDB4),
    onAccent: Color(0xFF0E201C),
    accentSoft: Color(0xFF2A3E3A),
    snackBackground: Color(0xFFE9E6E1),
    snackForeground: Color(0xFF1F1E1B),
    snackAction: Color(0xFF2F5A52),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  const AppTheme._();

  static const List<String> _fontFallback = <String>[
    'Noto Sans Arabic',
    'Noto Naskh Arabic',
    'Noto Sans',
  ];

  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    ).copyWith(
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.ink,
      secondary: c.accent,
      onSecondary: c.onAccent,
      surface: c.background,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      outline: c.muted,
      outlineVariant: c.divider,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.background,
      surfaceContainer: c.field,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.field,
      inverseSurface: c.snackBackground,
      onInverseSurface: c.snackForeground,
      inversePrimary: c.snackAction,
      surfaceTint: Colors.transparent,
      shadow: Colors.transparent,
      scrim: const Color(0x8A000000),
    );

    final TextTheme base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
    ).textTheme.apply(
      bodyColor: c.ink,
      displayColor: c.ink,
      fontFamilyFallback: _fontFallback,
    );

    final TextTheme text = base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 19,
        height: 1.45,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16.5,
        height: 1.55,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14.5,
        height: 1.65,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 13,
        height: 1.6,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 15,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );

    OutlineInputBorder fieldBorder(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: text,
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.22),
        selectionHandleColor: c.accent,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        side: BorderSide(color: c.muted, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          return states.contains(WidgetState.selected)
              ? c.accent
              : Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll<Color>(c.onAccent),
        overlayColor: WidgetStateProperty.resolveWith<Color>((states) {
          final active = states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          return active ? c.accent.withValues(alpha: 0.10) : Colors.transparent;
        }),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            final active = states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused);
            return active ? c.ink : c.muted;
          }),
          overlayColor: WidgetStatePropertyAll<Color>(
            c.accent.withValues(alpha: 0.08),
          ),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(44, 44)),
          padding: const WidgetStatePropertyAll<EdgeInsets>(
            EdgeInsets.all(10),
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: c.divider,
          disabledForegroundColor: c.muted,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.muted,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        extendedTextStyle: text.labelLarge,
        extendedPadding: const EdgeInsetsDirectional.only(
          start: 22,
          end: 26,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.snackBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: c.snackForeground,
          fontWeight: FontWeight.w400,
        ),
        actionTextColor: c.snackAction,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.field,
        hintStyle: text.titleMedium?.copyWith(
          color: c.muted,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: fieldBorder(c.divider, 1),
        enabledBorder: fieldBorder(c.divider, 1),
        focusedBorder: fieldBorder(c.accent, 1.5),
        errorBorder: fieldBorder(scheme.error, 1),
        focusedErrorBorder: fieldBorder(scheme.error, 1.5),
      ),
    );
  }
}
