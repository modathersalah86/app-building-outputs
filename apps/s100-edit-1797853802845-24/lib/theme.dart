import 'package:flutter/material.dart';

const Color seedColor = Color(0xFF2F6D5A);

ThemeData buildAppTheme(Brightness brightness) {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  final ThemeData base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final TextTheme textTheme = base.textTheme.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );

  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStatePropertyAll<TextStyle?>(
        textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      space: 1,
      thickness: 1,
    ),
  );
}

Color accentOn(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return Color.lerp(color, Colors.white, 0.45) ?? color;
  }
  return color;
}

Color onAccent(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF10231B)
      : Colors.white;
}

Color successColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF8FD6A8)
      : const Color(0xFF2E7D4F);
}

Color onSuccessColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF10341F)
      : Colors.white;
}
