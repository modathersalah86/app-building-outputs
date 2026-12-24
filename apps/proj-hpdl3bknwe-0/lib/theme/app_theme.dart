import 'package:flutter/material.dart';

import '../models/weather_city.dart';

@immutable
class WeatherPalette extends ThemeExtension<WeatherPalette> {
  const WeatherPalette({
    required this.heroTop,
    required this.heroBottom,
    required this.onHero,
    required this.heroAccent,
    required this.sun,
    required this.cloud,
    required this.rain,
    required this.thunder,
    required this.dust,
  });

  final Color heroTop;
  final Color heroBottom;
  final Color onHero;
  final Color heroAccent;
  final Color sun;
  final Color cloud;
  final Color rain;
  final Color thunder;
  final Color dust;

  static const WeatherPalette light = WeatherPalette(
    heroTop: Color(0xFF0B6E6A),
    heroBottom: Color(0xFF06454C),
    onHero: Color(0xFFFFFFFF),
    heroAccent: Color(0xFFFFD27D),
    sun: Color(0xFF9A5600),
    cloud: Color(0xFF4F6068),
    rain: Color(0xFF176A9E),
    thunder: Color(0xFF5B4799),
    dust: Color(0xFF9B4F12),
  );

  static const WeatherPalette dark = WeatherPalette(
    heroTop: Color(0xFF0D6262),
    heroBottom: Color(0xFF05343C),
    onHero: Color(0xFFFFFFFF),
    heroAccent: Color(0xFFFFD27D),
    sun: Color(0xFFFFC46B),
    cloud: Color(0xFFC3D1D8),
    rain: Color(0xFF8DCCFF),
    thunder: Color(0xFFCFC2FF),
    dust: Color(0xFFF4B37E),
  );

  LinearGradient get heroGradient => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [heroTop, heroBottom],
      );

  Color conditionColor(WeatherCondition condition) {
    return switch (condition) {
      WeatherCondition.clear => sun,
      WeatherCondition.partlyCloudy => cloud,
      WeatherCondition.cloudy => cloud,
      WeatherCondition.lightRain => rain,
      WeatherCondition.thunderstorm => thunder,
      WeatherCondition.dust => dust,
    };
  }

  @override
  WeatherPalette copyWith({
    Color? heroTop,
    Color? heroBottom,
    Color? onHero,
    Color? heroAccent,
    Color? sun,
    Color? cloud,
    Color? rain,
    Color? thunder,
    Color? dust,
  }) {
    return WeatherPalette(
      heroTop: heroTop ?? this.heroTop,
      heroBottom: heroBottom ?? this.heroBottom,
      onHero: onHero ?? this.onHero,
      heroAccent: heroAccent ?? this.heroAccent,
      sun: sun ?? this.sun,
      cloud: cloud ?? this.cloud,
      rain: rain ?? this.rain,
      thunder: thunder ?? this.thunder,
      dust: dust ?? this.dust,
    );
  }

  @override
  WeatherPalette lerp(covariant ThemeExtension<WeatherPalette>? other, double t) {
    if (other is! WeatherPalette) return this;
    return WeatherPalette(
      heroTop: Color.lerp(heroTop, other.heroTop, t)!,
      heroBottom: Color.lerp(heroBottom, other.heroBottom, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroAccent: Color.lerp(heroAccent, other.heroAccent, t)!,
      sun: Color.lerp(sun, other.sun, t)!,
      cloud: Color.lerp(cloud, other.cloud, t)!,
      rain: Color.lerp(rain, other.rain, t)!,
      thunder: Color.lerp(thunder, other.thunder, t)!,
      dust: Color.lerp(dust, other.dust, t)!,
    );
  }
}

class AppTheme {
  static const Color _seed = Color(0xFF00696B);

  static ThemeData light() => _build(Brightness.light, WeatherPalette.light);

  static ThemeData dark() => _build(Brightness.dark, WeatherPalette.dark);

  static ThemeData _build(Brightness brightness, WeatherPalette palette) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
    final textTheme = _buildTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: scheme.shadow.withValues(alpha: 0.16),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        actionsPadding: const EdgeInsetsDirectional.only(end: 12),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.55),
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        height: 78,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        side: WidgetStatePropertyAll(
          BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
        textStyle: WidgetStatePropertyAll(
          textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        hintStyle: WidgetStatePropertyAll(
          textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        constraints: const BoxConstraints(minHeight: 56),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
      ),
      extensions: [palette],
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    TextStyle? style(
      TextStyle? source, {
      FontWeight? weight,
      double? height,
    }) {
      return source?.copyWith(
        fontWeight: weight,
        height: height,
        letterSpacing: 0,
      );
    }

    return base.copyWith(
      displayLarge: style(base.displayLarge, weight: FontWeight.w800, height: 1.05),
      headlineLarge: style(base.headlineLarge, weight: FontWeight.w800, height: 1.15),
      headlineMedium: style(base.headlineMedium, weight: FontWeight.w800, height: 1.2),
      headlineSmall: style(base.headlineSmall, weight: FontWeight.w800, height: 1.2),
      titleLarge: style(base.titleLarge, weight: FontWeight.w700, height: 1.3),
      titleMedium: style(base.titleMedium, weight: FontWeight.w700, height: 1.35),
      titleSmall: style(base.titleSmall, weight: FontWeight.w700, height: 1.35),
      bodyLarge: style(base.bodyLarge, height: 1.55),
      bodyMedium: style(base.bodyMedium, height: 1.55),
      bodySmall: style(base.bodySmall, height: 1.5),
      labelLarge: style(base.labelLarge, weight: FontWeight.w700, height: 1.3),
      labelMedium: style(base.labelMedium, weight: FontWeight.w600, height: 1.3),
      labelSmall: style(base.labelSmall, weight: FontWeight.w600, height: 1.35),
    );
  }
}
