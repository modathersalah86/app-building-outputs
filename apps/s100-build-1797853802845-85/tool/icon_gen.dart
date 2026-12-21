import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 85';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor('$name|$style');
  final bold = style.toLowerCase().contains('bold') ||
      style.toLowerCase().contains('expressive');

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintBackground(icon, palette);
  _paintSymbol(
    icon,
    palette,
    ringRadius: bold ? 250 : 235,
    stroke: bold ? 64 : 56,
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintForeground(icon: foreground, palette: palette, bold: bold);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));
  stdout.writeln('Wrote ${directory.path}/app_icon.png and app_icon_foreground.png');
}

class _Palette {
  const _Palette({
    required this.deep,
    required this.mid,
    required this.accent,
    required this.cream,
  });

  final int deep;
  final int mid;
  final int accent;
  final int cream;
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(deep: 0x18352B, mid: 0x2E6B57, accent: 0xA8E6C1, cream: 0xF4F8F3),
  _Palette(deep: 0x1C2440, mid: 0x3F5A9E, accent: 0xB8C9FF, cream: 0xF4F6FF),
  _Palette(deep: 0x3A211C, mid: 0x9C5344, accent: 0xFFD0B8, cream: 0xFFF6F0),
  _Palette(deep: 0x103138, mid: 0x2C6E78, accent: 0xA7E6E0, cream: 0xF1FBFA),
];

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

_Palette _paletteFor(String seed) {
  final palette = _palettes[_stableHash(seed) % _palettes.length];
  return palette;
}

img.ColorRgba8 _color(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

int _lerpChannel(int a, int b, double t) => (a + (b - a) * t).round();

int _mix(int a, int b, double t) {
  int channel(int shift) =>
      _lerpChannel((a >> shift) & 0xFF, (b >> shift) & 0xFF, t);
  return (channel(16) << 16) | (channel(8) << 8) | channel(0);
}

void _paintBackground(img.Image image, _Palette palette) {
  final top = _color(palette.deep);
  final bottom = _color(palette.mid);

  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final row = img.ColorRgba8(
      _lerpChannel(top.r.toInt(), bottom.r.toInt(), t),
      _lerpChannel(top.g.toInt(), bottom.g.toInt(), t),
      _lerpChannel(top.b.toInt(), bottom.b.toInt(), t),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: row,
    );
  }

  img.fillCircle(
    image,
    x: 240,
    y: 220,
    radius: 360,
    color: _color(palette.accent, 18),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 860,
    y: 880,
    radius: 430,
    color: _color(0x000000, 38),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 840,
    y: 150,
    radius: 170,
    color: _color(palette.cream, 12),
    antialias: true,
  );
}

void _paintForeground({
  required img.Image icon,
  required _Palette palette,
  required bool bold,
}) {
  final ringRadius = bold ? 190.0 : 185.0;
  final stroke = bold ? 50.0 : 46.0;
  const centerX = 512.0;
  const centerY = 512.0;
  final badgeRadius = (ringRadius + stroke * 2.4).round();

  img.fillCircle(
    icon,
    x: centerX.round(),
    y: centerY.round(),
    radius: badgeRadius,
    color: _color(palette.deep),
    antialias: true,
  );
  _strokeArc(
    icon,
    centerX,
    centerY,
    badgeRadius.toDouble(),
    0,
    math.pi * 2,
    10,
    _color(_mix(palette.deep, palette.cream, 0.24)),
  );

  _paintSymbol(
    icon,
    palette,
    ringRadius: ringRadius,
    stroke: stroke,
  );
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required double ringRadius,
  required double stroke,
}) {
  const centerX = 512.0;
  const centerY = 512.0;

  final baseRing = _color(_mix(palette.mid, palette.cream, 0.36));
  final accent = _color(palette.accent);
  final cream = _color(palette.cream);

  _strokeArc(
    image,
    centerX,
    centerY,
    ringRadius,
    0,
    math.pi * 2,
    stroke,
    baseRing,
  );
  _strokeArc(
    image,
    centerX,
    centerY,
    ringRadius,
    -math.pi / 2,
    -math.pi / 2 + math.pi * 5 / 3,
    stroke,
    accent,
  );

  final checkStroke = stroke * 0.9;
  _strokePolyline(
    image,
    <_Point>[
      _Point(centerX - ringRadius * 0.40, centerY + ringRadius * 0.02),
      _Point(centerX - ringRadius * 0.10, centerY + ringRadius * 0.32),
      _Point(centerX + ringRadius * 0.44, centerY - ringRadius * 0.34),
    ],
    checkStroke,
    cream,
  );

  final dotRadius = math.max(9.0, stroke * 0.34);
  final orbitRadius = ringRadius + stroke * 1.12;
  const dotAngles = <double>[
    math.pi * 0.10,
    math.pi * 0.62,
    math.pi * 1.16,
  ];
  for (var i = 0; i < dotAngles.length; i++) {
    final angle = dotAngles[i];
    final x = centerX + math.cos(angle) * orbitRadius;
    final y = centerY + math.sin(angle) * orbitRadius;
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: (i == 1 ? dotRadius * 1.15 : dotRadius).round(),
      color: i == 1 ? cream : accent,
      antialias: true,
    );
  }
}

void _strokeArc(
  img.Image image,
  double centerX,
  double centerY,
  double radius,
  double startAngle,
  double endAngle,
  double thickness,
  img.Color color,
) {
  final arcLength = (endAngle - startAngle).abs() * radius;
  final steps = math.max(24, (arcLength / 3).round());
  for (var i = 0; i <= steps; i++) {
    final angle = startAngle + (endAngle - startAngle) * (i / steps);
    final x = centerX + math.cos(angle) * radius;
    final y = centerY + math.sin(angle) * radius;
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: (thickness / 2).round(),
      color: color,
      antialias: true,
    );
  }
}

void _strokePolyline(
  img.Image image,
  List<_Point> points,
  double thickness,
  img.Color color,
) {
  for (var i = 0; i < points.length - 1; i++) {
    img.drawLine(
      image,
      x1: points[i].x.round(),
      y1: points[i].y.round(),
      x2: points[i + 1].x.round(),
      y2: points[i + 1].y.round(),
      color: color,
      thickness: thickness,
      antialias: true,
    );
  }
  final radius = (thickness / 2).round();
  for (final point in points) {
    img.fillCircle(
      image,
      x: point.x.round(),
      y: point.y.round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
