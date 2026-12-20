import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = _size / 2;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
    required this.ink,
  });

  final img.ColorRgba8 top;
  final img.ColorRgba8 bottom;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 ink;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: img.ColorRgba8(0, 75, 79, 255),
    bottom: img.ColorRgba8(14, 124, 121, 255),
    accent: img.ColorRgba8(255, 200, 92, 255),
    ink: img.ColorRgba8(0, 69, 72, 255),
  ),
  _Palette(
    top: img.ColorRgba8(11, 59, 92, 255),
    bottom: img.ColorRgba8(26, 127, 138, 255),
    accent: img.ColorRgba8(255, 209, 102, 255),
    ink: img.ColorRgba8(7, 54, 82, 255),
  ),
  _Palette(
    top: img.ColorRgba8(27, 67, 50, 255),
    bottom: img.ColorRgba8(46, 125, 91, 255),
    accent: img.ColorRgba8(255, 201, 112, 255),
    ink: img.ColorRgba8(20, 58, 43, 255),
  ),
];

int _hash(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _mix(img.ColorRgba8 a, img.ColorRgba8 b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    255,
  );
}

void _paintBackground(img.Image canvas, _Palette palette) {
  final img.ColorRgba8 top = palette.top;
  final img.ColorRgba8 bottom = palette.bottom;
  for (int y = 0; y < _size; y++) {
    final img.ColorRgba8 row = _mix(top, bottom, y / (_size - 1));
    img.drawLine(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: row,
    );
  }

  img.fillCircle(
    canvas,
    x: -80,
    y: 1100,
    radius: 460,
    color: img.ColorRgba8(255, 255, 255, 12),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 1010,
    y: 40,
    radius: 300,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _center.round(),
    y: _center.round(),
    radius: 392,
    color: img.ColorRgba8(0, 30, 32, 26),
    antialias: true,
  );
}

void _drawCheck(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double scale,
  required img.ColorRgba8 color,
}) {
  final double thickness = 52 * scale;
  final double capRadius = thickness / 2;
  final List<List<double>> points = <List<double>>[
    <double>[cx - 78 * scale, cy + 12 * scale],
    <double>[cx - 20 * scale, cy + 68 * scale],
    <double>[cx + 88 * scale, cy - 56 * scale],
  ];

  for (int i = 0; i < points.length - 1; i++) {
    final double dx = points[i + 1][0] - points[i][0];
    final double dy = points[i + 1][1] - points[i][1];
    final double distance = math.sqrt(dx * dx + dy * dy);
    final int steps = (distance / (capRadius * 0.25)).ceil();
    for (int step = 0; step <= steps; step++) {
      final double t = step / steps;
      img.fillCircle(
        canvas,
        x: (points[i][0] + dx * t).round(),
        y: (points[i][1] + dy * t).round(),
        radius: capRadius.round(),
        color: color,
        antialias: true,
      );
    }
  }
}

img.Image _render({
  required _Palette palette,
  required bool withBackground,
  required double scale,
}) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));

  if (withBackground) {
    _paintBackground(canvas, palette);
  }

  final img.ColorRgba8 cream = img.ColorRgba8(255, 243, 214, 255);
  final img.ColorRgba8 dimmed = img.ColorRgba8(255, 243, 214, 84);
  final double orbit = 280 * scale;
  final int dotRadius = (44 * scale).round();
  final int badgeRadius = (170 * scale).round();

  for (int i = 0; i < 7; i++) {
    final double angle = -math.pi / 2 + i * (2 * math.pi / 7);
    final int x = (_center + orbit * math.cos(angle)).round();
    final int y = (_center + orbit * math.sin(angle)).round();

    img.ColorRgba8 dotColor;
    if (i < 5) {
      dotColor = cream;
    } else if (i == 5) {
      dotColor = palette.accent;
    } else {
      dotColor = dimmed;
    }

    if (withBackground) {
      img.fillCircle(
        canvas,
        x: x,
        y: y + (6 * scale).round(),
        radius: dotRadius + (8 * scale).round(),
        color: img.ColorRgba8(0, 28, 30, 38),
        antialias: true,
      );
    }
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: dotRadius,
      color: dotColor,
      antialias: true,
    );
  }

  img.fillCircle(
    canvas,
    x: _center.round(),
    y: _center.round(),
    radius: badgeRadius,
    color: cream,
    antialias: true,
  );

  _drawCheck(
    canvas,
    cx: _center,
    cy: _center,
    scale: scale,
    color: palette.ink,
  );

  return canvas;
}

void _save(img.Image image, String path) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 27-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final img.Image icon = _render(
    palette: palette,
    withBackground: true,
    scale: 1.0,
  );
  _save(icon, 'assets/icon/app_icon.png');

  final img.Image foreground = _render(
    palette: palette,
    withBackground: false,
    scale: 0.82,
  );
  _save(foreground, 'assets/icon/app_icon_foreground.png');

  stdout.writeln('Generated icon for "$name" ($style)');
}
