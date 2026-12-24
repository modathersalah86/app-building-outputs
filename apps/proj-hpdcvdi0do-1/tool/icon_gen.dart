import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _scale = 2;
const int _canvasSize = _outputSize * _scale;

final img.Color _transparent = img.ColorRgba8(0, 0, 0, 0);

final img.Color _deepTeal = img.ColorRgba8(11, 69, 63, 255);
final img.Color _midTeal = img.ColorRgba8(16, 86, 77, 255);
final img.Color _lowTeal = img.ColorRgba8(13, 76, 69, 255);
final img.Color _ringTeal = img.ColorRgba8(27, 108, 98, 255);
final img.Color _dotTeal = img.ColorRgba8(38, 120, 109, 255);
final img.Color _gold = img.ColorRgba8(242, 198, 109, 255);
final img.Color _goldLight = img.ColorRgba8(255, 225, 163, 255);
final img.Color _heartShadow = img.ColorRgba8(231, 162, 140, 255);
final img.Color _heart = img.ColorRgba8(255, 217, 203, 255);
final img.Color _heartHighlight = img.ColorRgba8(255, 243, 236, 255);
final img.Color _cream = img.ColorRgba8(255, 240, 210, 255);
final img.Color _mutedGold = img.ColorRgba8(201, 155, 78, 255);

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'تعلم التواضع مع كوكشن';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _stableHash('$name|$style');

  final full = _render(withBackground: true, seed: seed);
  final foreground = _render(withBackground: false, seed: seed);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons for "$name" ($style).');
}

img.Image _render({required bool withBackground, required int seed}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(canvas, color: withBackground ? _deepTeal : _transparent);

  final jitterX = (seed % 41) - 20;
  final jitterY = ((seed ~/ 41) % 41) - 20;
  final sparkleTilt = ((seed ~/ 1681) % 9) * 0.025;

  if (withBackground) {
    _drawBackground(
        canvas, jitterX.toDouble(), jitterY.toDouble(), sparkleTilt);
  }
  _drawSymbol(canvas, sparkleTilt);
  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );
}

void _drawBackground(img.Image canvas, double jx, double jy, double tilt) {
  _circle(canvas, 812 + jx, 156 + jy, 388, _midTeal);
  _circle(canvas, 128 - jx * 0.5, 922 - jy * 0.5, 452, _lowTeal);
  _ring(canvas, 512, 492, 368, 20, _ringTeal);

  _circle(canvas, 168 + jx, 242 + jy, 10, _dotTeal);
  _circle(canvas, 140 + jx, 276 + jy, 6, _dotTeal);
  _circle(canvas, 858 - jx, 886 - jy, 11, _dotTeal);
  _circle(canvas, 884 - jx, 846 - jy, 6, _dotTeal);

  _star(canvas, 166 + jx, 236 + jy, 34, 0.2 + tilt, _mutedGold);
  _star(canvas, 856 - jx, 892 - jy, 24, -0.12 - tilt, _mutedGold);
}

void _drawSymbol(img.Image canvas, double tilt) {
  const centerX = 512.0;
  const heartCenterY = 459.0;

  final shadowHeart = _heartPoints(centerX, heartCenterY + 9, 10.5, 180);
  _polygon(canvas, shadowHeart, _heartShadow);

  final mainHeart = _heartPoints(centerX, heartCenterY, 10.3, 180);
  _polygon(canvas, mainHeart, _heart);

  final highlight = <math.Point<double>>[];
  for (var i = 0; i <= 28; i++) {
    final t = 0.66 + (0.42 * i / 28);
    highlight.add(_heartPoint(centerX, heartCenterY, 10.3, t));
  }
  _stroke(canvas, highlight, 10, _heartHighlight);

  _curve(canvas, const math.Point(264, 548), const math.Point(280, 648),
      const math.Point(494, 676), 54, _gold);
  _curve(canvas, const math.Point(760, 548), const math.Point(744, 648),
      const math.Point(530, 676), 54, _gold);

  _curve(canvas, const math.Point(270, 556), const math.Point(310, 504),
      const math.Point(430, 548), 36, _goldLight);
  _curve(canvas, const math.Point(754, 556), const math.Point(714, 504),
      const math.Point(594, 548), 36, _goldLight);

  _star(canvas, 744, 388, 34, 0.18 + tilt, _cream);
  _star(canvas, 286, 404, 22, -0.14 - tilt, _gold);
  _circle(canvas, 762, 446, 6, _cream);
  _circle(canvas, 712, 350, 4, _cream);
}

math.Point<double> _heartPoint(double cx, double cy, double scale, double t) {
  final s = math.sin(t);
  final x = 16 * s * s * s;
  final y = 13 * math.cos(t) -
      5 * math.cos(2 * t) -
      2 * math.cos(3 * t) -
      math.cos(4 * t);
  return math.Point(cx + x * scale, cy + (-y - 6) * scale);
}

List<math.Point<double>> _heartPoints(
  double cx,
  double cy,
  double scale,
  int samples,
) {
  return [
    for (var i = 0; i < samples; i++)
      _heartPoint(cx, cy, scale, 2 * math.pi * i / samples),
  ];
}

void _curve(
  img.Image canvas,
  math.Point<double> p0,
  math.Point<double> p1,
  math.Point<double> p2,
  double width,
  img.Color color,
) {
  const steps = 72;
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final u = 1 - t;
    final x = u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x;
    final y = u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y;
    _circle(canvas, x, y, width / 2, color);
  }
}

void _stroke(
  img.Image canvas,
  List<math.Point<double>> points,
  double width,
  img.Color color,
) {
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i];
    final b = points[i + 1];
    const steps = 4;
    for (var step = 0; step <= steps; step++) {
      final t = step / steps;
      _circle(
        canvas,
        a.x + (b.x - a.x) * t,
        a.y + (b.y - a.y) * t,
        width / 2,
        color,
      );
    }
  }
}

void _ring(
  img.Image canvas,
  double cx,
  double cy,
  double radius,
  double thickness,
  img.Color color,
) {
  const steps = 280;
  for (var i = 0; i < steps; i++) {
    final angle = 2 * math.pi * i / steps;
    _circle(
      canvas,
      cx + math.cos(angle) * radius,
      cy + math.sin(angle) * radius,
      thickness / 2,
      color,
    );
  }
}

void _star(
  img.Image canvas,
  double cx,
  double cy,
  double outer,
  double rotation,
  img.Color color,
) {
  final inner = outer * 0.24;
  final points = <math.Point<double>>[];
  for (var i = 0; i < 8; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = rotation - math.pi / 2 + i * math.pi / 4;
    points.add(
      math.Point(cx + math.cos(angle) * radius, cy + math.sin(angle) * radius),
    );
  }
  _polygon(canvas, points, color);
}

void _polygon(
    img.Image canvas, List<math.Point<double>> points, img.Color color) {
  img.fillPolygon(
    canvas,
    vertices: [
      for (final point in points) img.Point(point.x * _scale, point.y * _scale),
    ],
    color: color,
  );
}

void _circle(
    img.Image canvas, double x, double y, double radius, img.Color color) {
  img.fillCircle(
    canvas,
    x: (x * _scale).round(),
    y: (y * _scale).round(),
    radius: (radius * _scale).round(),
    color: color,
    antialias: true,
  );
}

int _stableHash(String value) {
  var hash = 17;
  for (final rune in value.runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }
  return hash;
}
