import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 64';
  final style = args.length > 1 ? args[1].toLowerCase() : 'modern';
  final palette = _paletteFor(style);

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(icon, color: palette.canvas);
  _roundedRect(
    icon,
    x: 72,
    y: 72,
    width: 880,
    height: 880,
    radius: 210,
    color: palette.tile,
  );
  _drawSymbol(icon, palette, 512, 512);

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _fillCircle(foreground, 512, 512, 300, palette.tile);
  _drawSymbol(foreground, palette, 512, 512);

  final outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    '${outputDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated Stress 64 icon for "$name" with style "$style".');
}

class _Palette {
  const _Palette({
    required this.canvas,
    required this.tile,
    required this.ring,
    required this.accent,
    required this.check,
  });

  final img.Color canvas;
  final img.Color tile;
  final img.Color ring;
  final img.Color accent;
  final img.Color check;
}

_Palette _paletteFor(String style) {
  if (style.contains('warm') ||
      style.contains('playful') ||
      style.contains('expressive')) {
    return _Palette(
      canvas: img.ColorRgba8(255, 240, 228, 255),
      tile: img.ColorRgba8(122, 62, 38, 255),
      ring: img.ColorRgba8(255, 206, 168, 255),
      accent: img.ColorRgba8(255, 137, 92, 255),
      check: img.ColorRgba8(255, 250, 245, 255),
    );
  }
  if (style.contains('cool') || style.contains('bold')) {
    return _Palette(
      canvas: img.ColorRgba8(230, 240, 255, 255),
      tile: img.ColorRgba8(27, 54, 110, 255),
      ring: img.ColorRgba8(160, 205, 255, 255),
      accent: img.ColorRgba8(255, 190, 100, 255),
      check: img.ColorRgba8(246, 250, 255, 255),
    );
  }
  return _Palette(
    canvas: img.ColorRgba8(232, 244, 238, 255),
    tile: img.ColorRgba8(23, 73, 60, 255),
    ring: img.ColorRgba8(158, 227, 196, 255),
    accent: img.ColorRgba8(255, 184, 107, 255),
    check: img.ColorRgba8(244, 255, 249, 255),
  );
}

void _drawSymbol(img.Image image, _Palette palette, int cx, int cy) {
  const ringRadius = 238.0;
  const ringThickness = 36.0;
  const startAngle = -math.pi / 2 + 0.42;
  const sweep = math.pi * 2 - 0.95;

  _drawArc(
    image,
    cx.toDouble(),
    cy.toDouble(),
    ringRadius,
    startAngle,
    sweep,
    ringThickness,
    palette.ring,
  );

  final dotX = (cx + math.cos(startAngle) * ringRadius).round();
  final dotY = (cy + math.sin(startAngle) * ringRadius).round();
  _fillCircle(image, dotX, dotY, 31, palette.accent);

  const checkThickness = 74.0;
  _thickLine(image, 404, 522, 486, 604, checkThickness, palette.check);
  _thickLine(image, 486, 604, 648, 424, checkThickness, palette.check);
}

void _drawArc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double start,
  double sweep,
  double thickness,
  img.Color color,
) {
  final steps = math.max(32, (sweep.abs() * radius / 2).ceil());
  final radiusOfPen = (thickness / 2).round();
  for (var i = 0; i <= steps; i++) {
    final angle = start + sweep * i / steps;
    final x = (cx + math.cos(angle) * radius).round();
    final y = (cy + math.sin(angle) * radius).round();
    _fillCircle(image, x, y, radiusOfPen, color);
  }
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  double thickness,
  img.Color color,
) {
  final radius = (thickness / 2).round();
  final dx = (x2 - x1).toDouble();
  final dy = (y2 - y1).toDouble();
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / 1.5).ceil());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final x = (x1 + dx * t).round();
    final y = (y1 + dy * t).round();
    _fillCircle(image, x, y, radius, color);
  }
}

void _fillCircle(
  img.Image image,
  int x,
  int y,
  int radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: x,
    y: y,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _roundedRect(
  img.Image image, {
  required int x,
  required int y,
  required int width,
  required int height,
  required int radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: x,
    y1: y + radius,
    x2: x + width - 1,
    y2: y + height - radius - 1,
    color: color,
  );
  img.fillRect(
    image,
    x1: x + radius,
    y1: y,
    x2: x + width - radius - 1,
    y2: y + height - 1,
    color: color,
  );
  _fillCircle(image, x + radius, y + radius, radius, color);
  _fillCircle(image, x + width - radius - 1, y + radius, radius, color);
  _fillCircle(image, x + radius, y + height - radius - 1, radius, color);
  _fillCircle(
    image,
    x + width - radius - 1,
    y + height - radius - 1,
    radius,
    color,
  );
}
