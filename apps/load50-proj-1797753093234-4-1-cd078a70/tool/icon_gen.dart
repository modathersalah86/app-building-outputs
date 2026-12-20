import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _cx = 512;
const double _cy = 512;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exit(64);
  }

  final String name = args[0];
  final String style = args[1];
  final int seed = _seed(name, style);
  final double tilt = ((seed % 5) - 2) * 0.10;

  final img.Image background = _buildBackground(seed);
  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));

  _drawSymbol(background, scale: 1.07, tilt: tilt);
  _drawSymbol(foreground, scale: 1.0, tilt: tilt);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(background),
  );
  File('${output.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );
  stdout.writeln(
    'Generated ${output.path}/app_icon.png and app_icon_foreground.png',
  );
}

int _seed(String name, String style) {
  final String key =
      '${name.trim().toLowerCase()}|${style.trim().toLowerCase()}';
  int hash = 2166136261;
  for (final int unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _buildBackground(int seed) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  const int topR = 4;
  const int topG = 55;
  const int topB = 51;
  const int bottomR = 12;
  const int bottomG = 106;
  const int bottomB = 95;

  for (int y = 0; y < _size; y += 1) {
    final double t = y / (_size - 1);
    final int r = (topR + (bottomR - topR) * t).round();
    final int g = (topG + (bottomG - topG) * t).round();
    final int b = (topB + (bottomB - topB) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 210 + seed % 50,
    y: 180,
    radius: 430,
    color: img.ColorRgba8(126, 235, 201, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 870,
    y: 900 - seed % 40,
    radius: 380,
    color: img.ColorRgba8(255, 190, 104, 24),
    antialias: true,
  );
  img.drawCircle(
    image,
    x: _cx.round(),
    y: _cy.round(),
    radius: 404,
    color: img.ColorRgba8(255, 255, 255, 24),
    antialias: true,
  );
  return image;
}

void _drawSymbol(
  img.Image image, {
  required double scale,
  required double tilt,
}) {
  double sx(double value) => _cx + (value - _cx) * scale;
  double sy(double value) => _cy + (value - _cy) * scale;

  final img.Color ringColor = img.ColorRgba8(112, 235, 191, 255);
  final img.Color checkColor = img.ColorRgba8(255, 247, 232, 255);
  final img.Color sparkColor = img.ColorRgba8(255, 196, 107, 255);

  _drawArc(
    image,
    cx: sx(_cx),
    cy: sy(_cy),
    radius: 252 * scale,
    start: _radians(-12),
    sweep: _radians(296),
    thickness: (64 * scale).round(),
    color: ringColor,
  );

  _drawPolyline(
    image,
    <math.Point<double>>[
      math.Point<double>(sx(404), sy(506)),
      math.Point<double>(sx(486), sy(588)),
      math.Point<double>(sx(642), sy(418)),
    ],
    thickness: 56 * scale,
    color: checkColor,
  );

  _drawSpark(
    image,
    center: math.Point<double>(sx(704), sy(306)),
    arm: 42 * scale,
    thickness: 16 * scale,
    tilt: tilt,
    color: sparkColor,
  );
}

double _radians(double degrees) => degrees * math.pi / 180;

void _drawArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double start,
  required double sweep,
  required int thickness,
  required img.Color color,
}) {
  final double capRadius = thickness / 2;
  final double spacing = math.max(1.5, thickness * 0.14);
  final int steps = math.max(
    1,
    (sweep.abs() * radius / spacing).ceil(),
  );
  for (int index = 0; index <= steps; index += 1) {
    final double angle = start + sweep * (index / steps);
    final math.Point<double> point = math.Point<double>(
      cx + math.cos(angle) * radius,
      cy + math.sin(angle) * radius,
    );
    _stampDot(image, point, capRadius, color);
  }
}

void _drawPolyline(
  img.Image image,
  List<math.Point<double>> points, {
  required double thickness,
  required img.Color color,
}) {
  for (int index = 0; index < points.length - 1; index += 1) {
    _stampSegment(
      image,
      points[index],
      points[index + 1],
      thickness / 2,
      color,
    );
  }
}

void _stampSegment(
  img.Image image,
  math.Point<double> start,
  math.Point<double> end,
  double radius,
  img.Color color,
) {
  final double dx = end.x - start.x;
  final double dy = end.y - start.y;
  final double length = math.sqrt(dx * dx + dy * dy);
  final double spacing = math.max(1.5, radius * 0.28);
  final int steps = math.max(1, (length / spacing).ceil());
  for (int index = 0; index <= steps; index += 1) {
    final double t = index / steps;
    _stampDot(
      image,
      math.Point<double>(start.x + dx * t, start.y + dy * t),
      radius,
      color,
    );
  }
}

void _stampDot(
  img.Image image,
  math.Point<double> center,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: center.x.round(),
    y: center.y.round(),
    radius: radius.round(),
    color: color,
    antialias: true,
  );
}

void _drawSpark(
  img.Image image, {
  required math.Point<double> center,
  required double arm,
  required double thickness,
  required double tilt,
  required img.Color color,
}) {
  final double cosTilt = math.cos(tilt);
  final double sinTilt = math.sin(tilt);
  final math.Point<double> tipA = math.Point<double>(
    center.x + cosTilt * arm,
    center.y + sinTilt * arm,
  );
  final math.Point<double> tipB = math.Point<double>(
    center.x - cosTilt * arm,
    center.y - sinTilt * arm,
  );
  final math.Point<double> tipC = math.Point<double>(
    center.x - sinTilt * arm,
    center.y + cosTilt * arm,
  );
  final math.Point<double> tipD = math.Point<double>(
    center.x + sinTilt * arm,
    center.y - cosTilt * arm,
  );

  _stampSegment(image, tipA, tipB, thickness / 2, color);
  _stampSegment(image, tipC, tipD, thickness / 2, color);
  _stampDot(image, center, thickness * 0.9, color);
}
