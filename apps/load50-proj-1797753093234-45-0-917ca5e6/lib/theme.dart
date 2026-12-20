import 'package:flutter/material.dart';

import 'models/habit.dart';

const Color _seedColor = Color(0xFF4B57D6);

@immutable
class TonePalette {
  const TonePalette({
    required this.container,
    required this.onContainer,
    required this.accent,
    required this.onAccent,
  });

  final Color container;
  final Color onContainer;
  final Color accent;
  final Color onAccent;
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.amber,
    required this.onAmber,
    required this.amberContainer,
    required this.onAmberContainer,
    required this.rose,
    required this.onRose,
    required this.roseContainer,
    required this.onRoseContainer,
    required this.ocean,
    required this.onOcean,
    required this.oceanContainer,
    required this.onOceanContainer,
    required this.berry,
    required this.onBerry,
    required this.berryContainer,
    required this.onBerryContainer,
  });

  static const AppColors light = AppColors(
    success: Color(0xFF1B7A4B),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFC6F0D8),
    onSuccessContainer: Color(0xFF063B21),
    amber: Color(0xFF8A5A00),
    onAmber: Color(0xFFFFFFFF),
    amberContainer: Color(0xFFFFE2A8),
    onAmberContainer: Color(0xFF2E1C00),
    rose: Color(0xFFA63A5A),
    onRose: Color(0xFFFFFFFF),
    roseContainer: Color(0xFFFFD9E2),
    onRoseContainer: Color(0xFF3F001A),
    ocean: Color(0xFF0A6C8C),
    onOcean: Color(0xFFFFFFFF),
    oceanContainer: Color(0xFFC4E8F5),
    onOceanContainer: Color(0xFF043440),
    berry: Color(0xFF8E3A9E),
    onBerry: Color(0xFFFFFFFF),
    berryContainer: Color(0xFFF4D9FF),
    onBerryContainer: Color(0xFF3B0A47),
  );

  static const AppColors dark = AppColors(
    success: Color(0xFF7FDCA4),
    onSuccess: Color(0xFF00391F),
    successContainer: Color(0xFF0B4F2D),
    onSuccessContainer: Color(0xFFB2F5CB),
    amber: Color(0xFFF5C36B),
    onAmber: Color(0xFF3F2A00),
    amberContainer: Color(0xFF5C4100),
    onAmberContainer: Color(0xFFFFDFA0),
    rose: Color(0xFFFFB1C5),
    onRose: Color(0xFF5F1130),
    roseContainer: Color(0xFF7D2947),
    onRoseContainer: Color(0xFFFFD9E2),
    ocean: Color(0xFF7DD3F0),
    onOcean: Color(0xFF003543),
    oceanContainer: Color(0xFF0B4D61),
    onOceanContainer: Color(0xFFC4E8F5),
    berry: Color(0xFFE9B0FF),
    onBerry: Color(0xFF4A0E5A),
    berryContainer: Color(0xFF5E2170),
    onBerryContainer: Color(0xFFF4D9FF),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color amber;
  final Color onAmber;
  final Color amberContainer;
  final Color onAmberContainer;
  final Color rose;
  final Color onRose;
  final Color roseContainer;
  final Color onRoseContainer;
  final Color ocean;
  final Color onOcean;
  final Color oceanContainer;
  final Color onOceanContainer;
  final Color berry;
  final Color onBerry;
  final Color berryContainer;
  final Color onBerryContainer;

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? amber,
    Color? onAmber,
    Color? amberContainer,
    Color? onAmberContainer,
    Color? rose,
    Color? onRose,
    Color? roseContainer,
    Color? onRoseContainer,
    Color? ocean,
    Color? onOcean,
    Color? oceanContainer,
    Color? onOceanContainer,
    Color? berry,
    Color? onBerry,
    Color? berryContainer,
    Color? onBerryContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      amber: amber ?? this.amber,
      onAmber: onAmber ?? this.onAmber,
      amberContainer: amberContainer ?? this.amberContainer,
      onAmberContainer: onAmberContainer ?? this.onAmberContainer,
      rose: rose ?? this.rose,
      onRose: onRose ?? this.onRose,
      roseContainer: roseContainer ?? this.roseContainer,
      onRoseContainer: onRoseContainer ?? this.onRoseContainer,
      ocean: ocean ?? this.ocean,
      onOcean: onOcean ?? this.onOcean,
      oceanContainer: oceanContainer ?? this.oceanContainer,
      onOceanContainer: onOceanContainer ?? this.onOceanContainer,
      berry: berry ?? this.berry,
      onBerry: onBerry ?? this.onBerry,
      berryContainer: berryContainer ?? this.berryContainer,
      onBerryContainer: onBerryContainer ?? this.onBerryContainer,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      onAmber: Color.lerp(onAmber, other.onAmber, t)!,
      amberContainer: Color.lerp(amberContainer, other.amberContainer, t)!,
      onAmberContainer:
          Color.lerp(onAmberContainer, other.onAmberContainer, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      onRose: Color.lerp(onRose, other.onRose, t)!,
      roseContainer: Color.lerp(roseContainer, other.roseContainer, t)!,
      onRoseContainer: Color.lerp(onRoseContainer, other.onRoseContainer, t)!,
      ocean: Color.lerp(ocean, other.ocean, t)!,
      onOcean: Color.lerp(onOcean, other.onOcean, t)!,
      oceanContainer: Color.lerp(oceanContainer, other.oceanContainer, t)!,
      onOceanContainer:
          Color.lerp(onOceanContainer, other.onOceanContainer, t)!,
      berry: Color.lerp(berry, other.berry, t)!,
      onBerry: Color.lerp(onBerry, other.onBerry, t)!,
      berryContainer: Color.lerp(berryContainer, other.berryContainer, t)!,
      onBerryContainer:
          Color.lerp(onBerryContainer, other.onBerryContainer, t)!,
    );
  }
}

extension HabitTonePaletteX on HabitTone {
  TonePalette resolve(ColorScheme scheme, AppColors colors) {
    return switch (this) {
      HabitTone.indigo => TonePalette(
          container: scheme.primaryContainer,
          onContainer: scheme.onPrimaryContainer,
          accent: scheme.primary,
          onAccent: scheme.onPrimary,
        ),
      HabitTone.ocean => TonePalette(
          container: colors.oceanContainer,
          onContainer: colors.onOceanContainer,
          accent: colors.ocean,
          onAccent: colors.onOcean,
        ),
      HabitTone.berry => TonePalette(
          container: colors.berryContainer,
          onContainer: colors.onBerryContainer,
          accent: colors.berry,
          onAccent: colors.onBerry,
        ),
      HabitTone.forest => TonePalette(
          container: colors.successContainer,
          onContainer: colors.onSuccessContainer,
          accent: colors.success,
          onAccent: colors.onSuccess,
        ),
      HabitTone.honey => TonePalette(
          container: colors.amberContainer,
          onContainer: colors.onAmberContainer,
          accent: colors.amber,
          onAccent: colors.onAmber,
        ),
      HabitTone.rose => TonePalette(
          container: colors.roseContainer,
          onContainer: colors.onRoseContainer,
          accent: colors.rose,
          onAccent: colors.onRose,
        ),
    };
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final seededScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );
    final scheme = brightness == Brightness.dark
        ? seededScheme.copyWith(
            primaryContainer: const Color(0xFF2E3AA6),
            onPrimaryContainer: const Color(0xFFE2E3FF),
          )
        : seededScheme;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    final baseText = base.textTheme;
    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.4),
      bodySmall: baseText.bodySmall?.copyWith(height: 1.35),
    );
    final colors =
        brightness == Brightness.light ? AppColors.light : AppColors.dark;

    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color:
                selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          textStyle:
              textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outline),
          textStyle:
              textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: const StadiumBorder(),
          textStyle:
              textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle:
            textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle:
            textTheme.bodyLarge?.copyWith(color: scheme.primary),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }
}
