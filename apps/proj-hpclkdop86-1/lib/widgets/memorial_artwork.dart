import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../theme/app_theme.dart';

class MemorialArtwork extends StatelessWidget {
  const MemorialArtwork({super.key, required this.item, this.large = false});

  final MemorialItem item;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ArtPalette palette = item.palette;
    return Semantics(
      image: true,
      label: 'لوحة فنية تذكارية بعنوان ${item.title}',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[palette.start, palette.end],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              CustomPaint(
                painter: _ArtworkPainter(
                  palette: palette,
                  motif: item.motif,
                  seed: item.artSeed,
                ),
              ),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double shortest = math.min(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final double size = shortest * (large ? 0.46 : 0.56);
                  return Center(
                    child: _Emblem(
                      size: size,
                      icon: item.emblemIcon,
                      accent: palette.accent,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem({required this.size, required this.icon, required this.accent});

  final double size;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final double outer = size * 1.18;
    return SizedBox(
      width: outer,
      height: outer,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Colors.white.withValues(alpha: 0.24),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
              border: Border.all(
                color: accent.withValues(alpha: 0.95),
                width: math.max(2, size * 0.026),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: size * 0.22,
                  offset: Offset(0, size * 0.08),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: size * 0.46, color: AppColors.ivory),
          ),
        ],
      ),
    );
  }
}

class _ArtworkPainter extends CustomPainter {
  const _ArtworkPainter({
    required this.palette,
    required this.motif,
    required this.seed,
  });

  final ArtPalette palette;
  final ArtMotif motif;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double shortest = math.min(size.width, size.height);
    canvas.save();
    canvas.clipRect(rect);

    final Offset glowCenter = Offset(size.width * 0.68, size.height * 0.24);
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          palette.accent.withValues(alpha: 0.28),
          palette.accent.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: glowCenter, radius: shortest * 0.9),
      );
    canvas.drawRect(rect, glow);

    switch (motif) {
      case ArtMotif.sunrise:
        _paintSunrise(canvas, size, shortest);
      case ArtMotif.dunes:
        _paintDunes(canvas, size, shortest);
      case ArtMotif.river:
        _paintRiver(canvas, size, shortest);
      case ArtMotif.night:
        _paintNight(canvas, size, shortest, rect);
      case ArtMotif.peaks:
        _paintPeaks(canvas, size, shortest);
      case ArtMotif.rays:
        _paintRays(canvas, size, shortest);
    }

    final Paint shade = Paint()
      ..shader = LinearGradient(
        begin: Alignment.center,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.transparent,
          Colors.black.withValues(alpha: 0.3),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, shade);

    canvas.restore();
  }

  Color get _darkEnd => Color.lerp(palette.end, Colors.black, 0.28)!;

  void _paintSun(
    Canvas canvas,
    Size size,
    Offset center,
    double radius, {
    bool withRays = false,
  }) {
    canvas.drawCircle(
      center,
      radius * 2.1,
      Paint()..color = palette.accent.withValues(alpha: 0.13),
    );
    canvas.drawCircle(
      center,
      radius * 1.45,
      Paint()..color = palette.accent.withValues(alpha: 0.2),
    );
    if (withRays) {
      final Paint ray = Paint()
        ..color = palette.accent.withValues(alpha: 0.2)
        ..strokeWidth = math.max(2, radius * 0.07)
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 12; i++) {
        final double angle = (math.pi * 2 / 12) * i + 0.12;
        final Offset direction = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(
          center + direction * (radius * 1.6),
          center + direction * (radius * 2.3),
          ray,
        );
      }
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = palette.accent.withValues(alpha: 0.94),
    );
    canvas.drawCircle(
      center.translate(-radius * 0.22, -radius * 0.22),
      radius * 0.58,
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );
  }

  void _paintSunrise(Canvas canvas, Size size, double shortest) {
    final Offset sun = Offset(size.width * 0.72, size.height * 0.25);
    _paintSun(canvas, size, sun, shortest * 0.1, withRays: true);

    final Paint far = Paint()
      ..color = Color.lerp(
        palette.start,
        palette.accent,
        0.16,
      )!
          .withValues(alpha: 0.42);
    final Path farPath = Path()
      ..moveTo(0, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.55,
        size.width * 0.48,
        size.height * 0.65,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.74,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farPath, far);

    final Paint mid = Paint()..color = _darkEnd.withValues(alpha: 0.68);
    final Path midPath = Path()
      ..moveTo(0, size.height * 0.8)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.68,
        size.width * 0.42,
        size.height * 0.8,
        size.width * 0.62,
        size.height * 0.72,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.66,
        size.width * 0.9,
        size.height * 0.74,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(midPath, mid);

    final Paint near = Paint()..color = Colors.black.withValues(alpha: 0.26);
    final Path nearPath = Path()
      ..moveTo(0, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.8,
        size.width * 0.68,
        size.height * 0.91,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.97,
        size.width,
        size.height * 0.88,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearPath, near);

    final Paint horizon = Paint()
      ..color = palette.accent.withValues(alpha: 0.22)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.665)
        ..quadraticBezierTo(
          size.width * 0.22,
          size.height * 0.555,
          size.width * 0.48,
          size.height * 0.655,
        )
        ..quadraticBezierTo(
          size.width * 0.74,
          size.height * 0.745,
          size.width,
          size.height * 0.585,
        ),
      horizon,
    );
  }

  void _paintDunes(Canvas canvas, Size size, double shortest) {
    _paintSun(
      canvas,
      size,
      Offset(size.width * 0.28, size.height * 0.28),
      shortest * 0.085,
    );

    final Path farPath = Path()
      ..moveTo(0, size.height * 0.68)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.54,
        size.width * 0.46,
        size.height * 0.56,
        size.width * 0.62,
        size.height * 0.66,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.74,
        size.width * 0.9,
        size.height * 0.68,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      farPath,
      Paint()
        ..color = Color.lerp(
          palette.start,
          palette.accent,
          0.2,
        )!
            .withValues(alpha: 0.5),
    );

    final Path midPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.68,
        size.width * 0.52,
        size.height * 0.86,
        size.width * 0.72,
        size.height * 0.76,
      )
      ..cubicTo(
        size.width * 0.86,
        size.height * 0.7,
        size.width * 0.94,
        size.height * 0.76,
        size.width,
        size.height * 0.74,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      midPath,
      Paint()..color = Color.lerp(palette.end, Colors.black, 0.12)!,
    );

    final Paint crest = Paint()
      ..color = palette.accent.withValues(alpha: 0.24)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.82)
        ..cubicTo(
          size.width * 0.24,
          size.height * 0.68,
          size.width * 0.52,
          size.height * 0.86,
          size.width * 0.72,
          size.height * 0.76,
        ),
      crest,
    );

    final Path nearPath = Path()
      ..moveTo(0, size.height * 0.94)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.82,
        size.width * 0.62,
        size.height * 0.97,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      nearPath,
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
  }

  void _paintRiver(Canvas canvas, Size size, double shortest) {
    _paintSun(
      canvas,
      size,
      Offset(size.width * 0.5, size.height * 0.23),
      shortest * 0.078,
    );

    final Paint reflection = Paint()
      ..color = palette.accent.withValues(alpha: 0.28)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.64),
      Offset(size.width * 0.64, size.height * 0.64),
      reflection,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.68),
      Offset(size.width * 0.58, size.height * 0.68),
      reflection,
    );

    final Path land = Path()
      ..moveTo(0, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.58,
        size.width * 0.5,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.74,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(land, Paint()..color = _darkEnd.withValues(alpha: 0.82));

    final Path river = Path()
      ..moveTo(size.width * 0.5, size.height * 0.66)
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.72,
        size.width * 0.42,
        size.height * 0.8,
        size.width * 0.34,
        size.height,
      )
      ..lineTo(size.width * 0.68, size.height)
      ..cubicTo(
        size.width * 0.6,
        size.height * 0.82,
        size.width * 0.54,
        size.height * 0.72,
        size.width * 0.5,
        size.height * 0.66,
      )
      ..close();
    canvas.drawPath(
      river,
      Paint()..color = palette.accent.withValues(alpha: 0.34),
    );

    final Paint ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.47, size.height * 0.78),
      Offset(size.width * 0.55, size.height * 0.78),
      ripple,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.88),
      Offset(size.width * 0.56, size.height * 0.88),
      ripple,
    );
  }

  void _paintNight(Canvas canvas, Size size, double shortest, Rect rect) {
    final math.Random random = math.Random(seed);
    for (int i = 0; i < 42; i++) {
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height * 0.64;
      final double radius = shortest * (0.004 + random.nextDouble() * 0.008);
      final bool warm = random.nextDouble() > 0.7;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = (warm ? palette.accent : Colors.white).withValues(
            alpha: 0.35 + random.nextDouble() * 0.45,
          ),
      );
    }

    final Offset moon = Offset(size.width * 0.74, size.height * 0.24);
    final double moonRadius = shortest * 0.095;
    canvas.drawCircle(
      moon,
      moonRadius * 2.2,
      Paint()..color = palette.accent.withValues(alpha: 0.1),
    );
    canvas.saveLayer(rect, Paint());
    canvas.drawCircle(
      moon,
      moonRadius,
      Paint()..color = palette.accent.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      moon.translate(-moonRadius * 0.42, -moonRadius * 0.08),
      moonRadius * 0.88,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    final Path hills = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.62,
        size.width * 0.42,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.82,
        size.width,
        size.height * 0.66,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      hills,
      Paint()..color = Color.lerp(palette.end, Colors.black, 0.35)!,
    );

    final Path nearHills = Path()
      ..moveTo(0, size.height * 0.9)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.78,
        size.width * 0.58,
        size.height * 0.9,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.96,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      nearHills,
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
  }

  void _paintPeaks(Canvas canvas, Size size, double shortest) {
    _paintSun(
      canvas,
      size,
      Offset(size.width * 0.7, size.height * 0.25),
      shortest * 0.085,
    );

    Offset p(double x, double y) => Offset(size.width * x, size.height * y);

    final Path back = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(p(0.22, 0.48).dx, p(0.22, 0.48).dy)
      ..lineTo(p(0.36, 0.62).dx, p(0.36, 0.62).dy)
      ..lineTo(p(0.56, 0.38).dx, p(0.56, 0.38).dy)
      ..lineTo(p(0.74, 0.62).dx, p(0.74, 0.62).dy)
      ..lineTo(p(0.88, 0.48).dx, p(0.88, 0.48).dy)
      ..lineTo(size.width, size.height * 0.64)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = palette.end.withValues(alpha: 0.78));

    final Path front = Path()
      ..moveTo(0, size.height * 0.84)
      ..lineTo(p(0.2, 0.66).dx, p(0.2, 0.66).dy)
      ..lineTo(p(0.35, 0.78).dx, p(0.35, 0.78).dy)
      ..lineTo(p(0.52, 0.6).dx, p(0.52, 0.6).dy)
      ..lineTo(p(0.68, 0.8).dx, p(0.68, 0.8).dy)
      ..lineTo(p(0.84, 0.66).dx, p(0.84, 0.66).dy)
      ..lineTo(size.width, size.height * 0.76)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      front,
      Paint()..color = Color.lerp(palette.end, Colors.black, 0.38)!,
    );

    final Paint ridge = Paint()
      ..color = palette.accent.withValues(alpha: 0.38)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(p(0.56, 0.38), p(0.5, 0.48), ridge);
    canvas.drawLine(p(0.52, 0.6), p(0.46, 0.7), ridge);
  }

  void _paintRays(Canvas canvas, Size size, double shortest) {
    final Offset origin = Offset(size.width * 0.5, size.height * 0.2);
    final double length = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    const int beamCount = 20;
    for (int i = 0; i < beamCount; i++) {
      final double angle = math.pi * (0.06 + (0.88 * i) / (beamCount - 1));
      const double halfWidth = 0.024;
      final Offset a = origin +
          Offset(math.cos(angle - halfWidth), math.sin(angle - halfWidth)) *
              length;
      final Offset b = origin +
          Offset(math.cos(angle + halfWidth), math.sin(angle + halfWidth)) *
              length;
      final Path beam = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..color = palette.accent.withValues(alpha: i.isEven ? 0.11 : 0.06),
      );
    }

    _paintSun(canvas, size, origin, shortest * 0.082);

    final Path horizon = Path()
      ..moveTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.76,
        size.width * 0.5,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.95,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(horizon, Paint()..color = _darkEnd.withValues(alpha: 0.82));
  }

  @override
  bool shouldRepaint(covariant _ArtworkPainter oldDelegate) {
    return oldDelegate.palette.start != palette.start ||
        oldDelegate.palette.end != palette.end ||
        oldDelegate.palette.accent != palette.accent ||
        oldDelegate.motif != motif ||
        oldDelegate.seed != seed;
  }
}
