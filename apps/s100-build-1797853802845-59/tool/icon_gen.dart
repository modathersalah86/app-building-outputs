// Generates the Stress 59 launcher icon without any network or font assets.
//
// Usage: dart run tool/icon_gen.dart "Stress 59" "Modern (Material 3)"
//
// The symbol is a rounded progress ring with one open gap and a bold check
// mark, recreated from Material Symbols "check_circle" / "task_alt" geometry.
// The output is deterministic: the same name and style always produce the
// same two PNG files.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = 512;

class _Palette {
  _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.track,
    required this.ring,
    required this.check,
    required this.accent,
  });

  final img.Color bgTop;
  final img.Color bgBottom;
  final img.Color glow;
  final img.Color track;
  final img.Color ring;
  final img.Color check;
  final img.Color accent;
}

class _Pt {
  const _Pt(this.x, this.y);

  final double x;
  final double y;
}

List<_Palette> _palettes() => [
      // Deep teal, mint ring, warm amber progress knob.
      _Palette(
        bgTop: img.ColorRgba8(8, 49, 45, 255),
        bgBottom: img.ColorRgba8(13, 96, 84, 255),
        glow: img.ColorRgba8(65, 183, 156, 46),
        track: img.ColorRgba8(236, 255, 249, 42),
        ring: img.ColorRgba8(139, 235, 205, 255),
        check: img.ColorRgba8(246, 255, 250, 255),
        accent: img.ColorRgba8(255, 197, 107, 255),
      ),
      // Indigo, periwinkle ring, apricot knob.
      _Palette(
        bgTop: img.ColorRgba8(20, 26, 58, 255),
        bgBottom: img.ColorRgba8(36, 48, 107, 255),
        glow: img.ColorRgba8(108, 123, 255, 46),
        track: img.ColorRgba8(238, 240, 255, 42),
        ring: img.ColorRgba8(159, 180, 255, 255),
        check: img.ColorRgba8(247, 248, 255, 255),
        accent: img.ColorRgba8(255, 184, 107, 255),
      ),
      // Forest green, soft lime ring, honey knob.
      _Palette(
        bgTop: img.ColorRgba8(16, 42, 22, 255),
        bgBottom: img.ColorRgba8(31, 90, 46, 255),
        glow: img.ColorRgba8(110, 205, 126, 46),
        track: img.ColorRgba8(238, 255, 242, 42),
        ring: img.ColorRgba8(155, 231, 168, 255),
        check: img.ColorRgba8(247, 255, 248, 255),
        accent: img.ColorRgba8(255, 210, 122, 255),
      ),
    ];

int _stableHash(String value) {
  var hash = 17;
  for (final int unit in value.toLowerCase().codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

double _clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

img.ColorRgba8 _lerpColor(img.Color a, img.Color b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    255,
  );
}

/// Paints a ring segment pixel by pixel. This avoids the beaded seams that
/// stamped circles leave behind when a translucent color overlaps itself.
void _drawArcBand(
  img.Image canvas, {
  required double radius,
  required double thickness,
  required double startDeg,
  required double sweepDeg,
  required img.Color color,
}) {
  final double half = thickness / 2;
  final double outer = radius + half;
  final double inner = math.max(0.0, radius - half);
  final double start = startDeg * math.pi / 180.0;
  final double sweep = sweepDeg * math.pi / 180.0;
  final bool fullRing = sweepDeg >= 359.999;

  final int x0 = math.max(0, (_center - outer - 1).floor());
  final int x1 = math.min(canvas.width - 1, (_center + outer + 1).ceil());
  final int y0 = math.max(0, (_center - outer - 1).floor());
  final int y1 = math.min(canvas.height - 1, (_center + outer + 1).ceil());

  for (var y = y0; y <= y1; y++) {
    final double dy = y + 0.5 - _center;
    for (var x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - _center;
      final double distance = math.sqrt(dx * dx + dy * dy);
      if (distance > outer + 0.75 || distance < inner - 0.75) {
        continue;
      }
      final double radial =
          _clamp01(outer - distance + 0.5) * _clamp01(distance - inner + 0.5);
      if (radial <= 0) {
        continue;
      }
      if (!fullRing) {
        double angle = math.atan2(dy, dx) - start;
        angle %= 2 * math.pi;
        if (angle < 0) {
          angle += 2 * math.pi;
        }
        if (angle > sweep) {
          continue;
        }
      }
      img.drawPixel(
        canvas,
        x,
        y,
        color,
        alpha: radial * color.aNormalized,
      );
    }
  }
}

/// Stamps overlapping filled circles along a polyline for a smooth, round
/// capped stroke.
void _drawStroke(
  img.Image canvas,
  List<_Pt> points,
  double thickness,
  img.Color color,
) {
  final int radius = (thickness / 2).round();
  for (var i = 0; i < points.length - 1; i++) {
    final _Pt a = points[i];
    final _Pt b = points[i + 1];
    final double dx = b.x - a.x;
    final double dy = b.y - a.y;
    final double distance = math.sqrt(dx * dx + dy * dy);
    final int steps = math.max(1, (distance / 1.5).ceil());
    for (var s = 0; s <= steps; s++) {
      final double t = s / steps;
      img.fillCircle(
        canvas,
        x: (a.x + dx * t).round(),
        y: (a.y + dy * t).round(),
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}

void _drawSymbol(
  img.Image canvas,
  _Palette palette, {
  required double sweepDeg,
}) {
  const double radius = 288;
  const double thickness = 48;
  const double startDeg = -18;
  const double halfPi = math.pi / 180.0;

  // Faint full ring so the open gap reads as progress, not a broken shape.
  _drawArcBand(
    canvas,
    radius: radius,
    thickness: thickness,
    startDeg: 0,
    sweepDeg: 360,
    color: palette.track,
  );

  _drawArcBand(
    canvas,
    radius: radius,
    thickness: thickness,
    startDeg: startDeg,
    sweepDeg: sweepDeg,
    color: palette.ring,
  );

  // Rounded start cap for the progress arc.
  final double startRad = startDeg * halfPi;
  img.fillCircle(
    canvas,
    x: (_center + math.cos(startRad) * radius).round(),
    y: (_center + math.sin(startRad) * radius).round(),
    radius: 24,
    color: palette.ring,
    antialias: true,
  );

  // Warm knob sits where the completed arc ends.
  final double endRad = (startDeg + sweepDeg) * halfPi;
  img.fillCircle(
    canvas,
    x: (_center + math.cos(endRad) * radius).round(),
    y: (_center + math.sin(endRad) * radius).round(),
    radius: 28,
    color: palette.accent,
    antialias: true,
  );

  // Bold check mark with round joints.
  const List<_Pt> check = [
    _Pt(406, 520),
    _Pt(486, 600),
    _Pt(630, 428),
  ];
  _drawStroke(canvas, check, 60, palette.check);
}

img.Image _buildBackground(_Palette palette) {
  final img.Image icon = img.Image(width: _size, height: _size);

  for (var y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    img.fillRect(
      icon,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _lerpColor(palette.bgTop, palette.bgBottom, t),
    );
  }

  // Soft tonal glow behind the symbol.
  img.fillCircle(
    icon,
    x: 512,
    y: 500,
    radius: 446,
    color: palette.glow,
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 512,
    y: 512,
    radius: 356,
    color: img.ColorRgba8(255, 255, 255, 12),
    antialias: true,
  );

  return icon;
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args.length > 1 ? args[1] : 'modern';
  final String styleKey = style.toLowerCase();

  final List<_Palette> palettes = _palettes();
  final bool isModern =
      styleKey.contains('modern') || styleKey.contains('material');
  final _Palette palette =
      isModern ? palettes[0] : palettes[_stableHash(name) % palettes.length];

  final double sweepDeg = styleKey.contains('expressive') ? 286 : 300;

  // 1024x1024 opaque icon.
  final img.Image icon = _buildBackground(palette);
  _drawSymbol(icon, palette, sweepDeg: sweepDeg);

  // 1024x1024 transparent foreground; the whole symbol stays inside the
  // central 66% adaptive safe zone (radius 337 px around the centre).
  final img.Image foreground =
      img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, sweepDeg: sweepDeg);

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icon set for "$name" ($style) in assets/icon/');
}
