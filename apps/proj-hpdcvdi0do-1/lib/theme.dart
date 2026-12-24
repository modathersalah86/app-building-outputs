import 'package:flutter/material.dart';

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
  });

  static AppSemanticColors of(BuildContext context) {
    return Theme.of(context).extension<AppSemanticColors>()!;
  }

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    );
  }

  @override
  AppSemanticColors lerp(
      covariant ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
    );
  }
}

ColorScheme _lightScheme() {
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B6B5F),
    brightness: Brightness.light,
  );
  return base.copyWith(
    primary: const Color(0xFF0A6258),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFB4EFE5),
    onPrimaryContainer: const Color(0xFF00201C),
    secondary: const Color(0xFF4B635D),
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFCEE9E2),
    onSecondaryContainer: const Color(0xFF071F1B),
    tertiary: const Color(0xFF8F4C36),
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFFFDBCF),
    onTertiaryContainer: const Color(0xFF3B0A00),
    error: const Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF410002),
    surface: const Color(0xFFF8FAF7),
    onSurface: const Color(0xFF191C1B),
    surfaceDim: const Color(0xFFD8DBD8),
    surfaceBright: const Color(0xFFF8FAF7),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFF2F5F2),
    surfaceContainer: const Color(0xFFECEFEC),
    surfaceContainerHigh: const Color(0xFFE6EAE7),
    surfaceContainerHighest: const Color(0xFFE0E4E1),
    onSurfaceVariant: const Color(0xFF404945),
    outline: const Color(0xFF707975),
    outlineVariant: const Color(0xFFBFC9C4),
    inverseSurface: const Color(0xFF2D3130),
    onInverseSurface: const Color(0xFFEFF1EF),
    inversePrimary: const Color(0xFF83D9CD),
  );
}

ColorScheme _darkScheme() {
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B6B5F),
    brightness: Brightness.dark,
  );
  return base.copyWith(
    primary: const Color(0xFF7AD9CD),
    onPrimary: const Color(0xFF003731),
    primaryContainer: const Color(0xFF0B4F48),
    onPrimaryContainer: const Color(0xFFA6F2E7),
    secondary: const Color(0xFFB5CCC5),
    onSecondary: const Color(0xFF20332F),
    secondaryContainer: const Color(0xFF344A45),
    onSecondaryContainer: const Color(0xFFD1E8E1),
    tertiary: const Color(0xFFFFB59E),
    onTertiary: const Color(0xFF55200E),
    tertiaryContainer: const Color(0xFF72351F),
    onTertiaryContainer: const Color(0xFFFFDBCF),
    error: const Color(0xFFFFB4AB),
    onError: const Color(0xFF690005),
    errorContainer: const Color(0xFF93000A),
    onErrorContainer: const Color(0xFFFFDAD6),
    surface: const Color(0xFF101413),
    onSurface: const Color(0xFFE0E3E1),
    surfaceDim: const Color(0xFF101413),
    surfaceBright: const Color(0xFF363A39),
    surfaceContainerLowest: const Color(0xFF0B0F0E),
    surfaceContainerLow: const Color(0xFF191D1C),
    surfaceContainer: const Color(0xFF1D2120),
    surfaceContainerHigh: const Color(0xFF272B2A),
    surfaceContainerHighest: const Color(0xFF323635),
    onSurfaceVariant: const Color(0xFFBFC9C4),
    outline: const Color(0xFF89938E),
    outlineVariant: const Color(0xFF404945),
    inverseSurface: const Color(0xFFE0E3E1),
    onInverseSurface: const Color(0xFF2D3130),
    inversePrimary: const Color(0xFF0A6258),
  );
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark ? _darkScheme() : _lightScheme();
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
  );
  final text = base.textTheme;

  final textTheme = text.copyWith(
    displaySmall:
        text.displaySmall?.copyWith(fontWeight: FontWeight.w800, height: 1.3),
    headlineMedium: text.headlineMedium
        ?.copyWith(fontWeight: FontWeight.w800, height: 1.35),
    headlineSmall:
        text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.4),
    titleLarge:
        text.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.45),
    titleMedium:
        text.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.45),
    titleSmall:
        text.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.45),
    bodyLarge: text.bodyLarge?.copyWith(height: 1.65),
    bodyMedium: text.bodyMedium?.copyWith(height: 1.65),
    bodySmall: text.bodySmall?.copyWith(height: 1.55),
    labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    labelMedium: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
  );

  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );

  final semantic = isDark
      ? const AppSemanticColors(
          success: Color(0xFF7ADB9A),
          onSuccess: Color(0xFF00391C),
          successContainer: Color(0xFF0E3B22),
          onSuccessContainer: Color(0xFFB8F5CD),
        )
      : const AppSemanticColors(
          success: Color(0xFF1B6B3A),
          onSuccess: Colors.white,
          successContainer: Color(0xFFD7F5E0),
          onSuccessContainer: Color(0xFF073B1D),
        );

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme,
    extensions: [semantic],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          size: 24,
        );
      }),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: scheme.secondaryContainer,
      disabledColor: scheme.surfaceContainer,
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      secondaryLabelStyle: TextStyle(color: scheme.onSecondaryContainer),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      linearMinHeight: 8,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      shape: buttonShape,
    ),
  );
}
