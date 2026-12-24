import 'package:flutter/material.dart';

import '../models/weather_city.dart';
import '../theme/app_theme.dart';

extension WeatherThemeContext on BuildContext {
  WeatherPalette get weatherPalette =>
      Theme.of(this).extension<WeatherPalette>() ?? WeatherPalette.light;
}

extension WeatherConditionVisuals on WeatherCondition {
  IconData get icon {
    return switch (this) {
      WeatherCondition.clear => Icons.wb_sunny_rounded,
      WeatherCondition.partlyCloudy => Icons.wb_cloudy_rounded,
      WeatherCondition.cloudy => Icons.cloud_rounded,
      WeatherCondition.lightRain => Icons.grain_rounded,
      WeatherCondition.thunderstorm => Icons.thunderstorm_rounded,
      WeatherCondition.dust => Icons.air_rounded,
    };
  }

  Color colorIn(WeatherPalette palette) => palette.conditionColor(this);
}

class ConditionIconBadge extends StatelessWidget {
  const ConditionIconBadge({
    super.key,
    required this.condition,
    this.size = 48,
  });

  final WeatherCondition condition;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.weatherPalette;
    final brightness = Theme.of(context).brightness;
    final color = condition.colorIn(palette);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: brightness == Brightness.light ? 0.14 : 0.22,
        ),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(condition.icon, size: size * 0.54, color: color),
    );
  }
}

class WeatherArtwork extends StatelessWidget {
  const WeatherArtwork({
    super.key,
    required this.condition,
    this.size = 104,
  });

  final WeatherCondition condition;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.weatherPalette;
    final gold = palette.heroAccent;
    final white = palette.onHero;
    const sky = Color(0xFFBFE8FF);

    final Widget artwork = switch (condition) {
      WeatherCondition.clear => Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.94,
              height: size * 0.94,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: white.withValues(alpha: 0.08),
                border: Border.all(
                  color: gold.withValues(alpha: 0.30),
                  width: 1.5,
                ),
              ),
            ),
            Icon(Icons.wb_sunny_rounded, size: size * 0.66, color: gold),
          ],
        ),
      WeatherCondition.partlyCloudy => Stack(
          children: [
            Positioned(
              top: size * 0.02,
              right: size * 0.02,
              child: Icon(
                Icons.wb_sunny_rounded,
                size: size * 0.50,
                color: gold,
              ),
            ),
            Positioned(
              bottom: size * 0.08,
              left: size * 0.0,
              child: Icon(Icons.cloud_rounded, size: size * 0.78, color: white),
            ),
          ],
        ),
      WeatherCondition.cloudy => Stack(
          children: [
            Positioned(
              top: size * 0.12,
              right: size * 0.08,
              child: Icon(
                Icons.cloud_rounded,
                size: size * 0.56,
                color: white.withValues(alpha: 0.55),
              ),
            ),
            Positioned(
              bottom: size * 0.12,
              left: size * 0.02,
              child: Icon(Icons.cloud_rounded, size: size * 0.80, color: white),
            ),
          ],
        ),
      WeatherCondition.lightRain => Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: const Alignment(0, -0.46),
              child: Icon(Icons.cloud_rounded, size: size * 0.78, color: white),
            ),
            Align(
              alignment: const Alignment(-0.42, 0.58),
              child: Icon(
                Icons.water_drop_rounded,
                size: size * 0.20,
                color: sky,
              ),
            ),
            Align(
              alignment: const Alignment(0.0, 0.76),
              child: Icon(
                Icons.water_drop_rounded,
                size: size * 0.24,
                color: sky,
              ),
            ),
            Align(
              alignment: const Alignment(0.44, 0.56),
              child: Icon(
                Icons.water_drop_rounded,
                size: size * 0.20,
                color: sky,
              ),
            ),
          ],
        ),
      WeatherCondition.thunderstorm => Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: const Alignment(0, -0.46),
              child: Icon(Icons.cloud_rounded, size: size * 0.78, color: white),
            ),
            Align(
              alignment: const Alignment(-0.54, 0.54),
              child: Icon(
                Icons.water_drop_rounded,
                size: size * 0.17,
                color: sky,
              ),
            ),
            Align(
              alignment: const Alignment(0.54, 0.54),
              child: Icon(
                Icons.water_drop_rounded,
                size: size * 0.17,
                color: sky,
              ),
            ),
            Align(
              alignment: const Alignment(0.0, 0.56),
              child: Icon(
                Icons.flash_on_rounded,
                size: size * 0.42,
                color: gold,
              ),
            ),
          ],
        ),
      WeatherCondition.dust => Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: const Alignment(0.42, -0.48),
              child: Icon(
                Icons.wb_sunny_rounded,
                size: size * 0.46,
                color: gold.withValues(alpha: 0.92),
              ),
            ),
            Align(
              alignment: const Alignment(-0.02, 0.12),
              child: Icon(Icons.air_rounded, size: size * 0.88, color: white),
            ),
            Align(
              alignment: const Alignment(0.46, 0.62),
              child: Container(
                width: size * 0.075,
                height: size * 0.075,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.72),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0.26, 0.78),
              child: Container(
                width: size * 0.055,
                height: size * 0.055,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.56),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
    };

    return SizedBox(width: size, height: size, child: artwork);
  }
}

class HeroBackdropPainter extends CustomPainter {
  const HeroBackdropPainter({required this.accent, required this.ink});

  final Color accent;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()..color = accent.withValues(alpha: 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.0, size.height * 0.06),
      size.width * 0.30,
      glowPaint,
    );

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ink.withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.02, size.height * 0.1),
      size.width * 0.37,
      arcPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.02, size.height * 0.1),
      size.width * 0.49,
      arcPaint,
    );

    final dunePaint = Paint()..color = ink.withValues(alpha: 0.07);
    final dunes = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.72,
        size.width * 0.46,
        size.height * 0.84,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.97,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(dunes, dunePaint);

    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent.withValues(alpha: 0.16);
    final ridge = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.70,
        size.width * 0.48,
        size.height * 0.82,
      );
    canvas.drawPath(ridge, highlight);
  }

  @override
  bool shouldRepaint(covariant HeroBackdropPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.ink != ink;
}
