import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final img.Color accent = _accentFor(name, style);

  final img.Image background = _newImage();
  _paintBackground(background);
  _paintGlow(background);
  _paintSymbol(background, scale: 1.0, accent: accent, shadow: true);

  final img.Image foreground = _newImage();
  _paintSymbol(foreground, scale: 0.68, accent: accent, shadow: false);

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" (style: $style).');
}

img.Image _newImage() {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  return image;
}

img.Color _accentFor(String name, String style) {
  const List<List<int>> palette = <List<int>>[
    <int>[255, 138, 101],
    <int>[255, 183, 77],
    <int>[186, 104, 200],
    <int>[244, 143, 177],
  ];
  int hash = 0;
  for (final int unit in '$name|$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final List<int> rgb = palette[hash % palette.length];
  return img.ColorRgba8(rgb[0], rgb[1], rgb[2], 255);
}

void _paintBackground(img.Image image) {
  const List<int> top = <int>[12, 74, 68];
  const List<int> bottom = <int>[26, 122, 108];
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final int r = (top[0] + (bottom[0] - top[0]) * t).round();
    final int g = (top[1] + (bottom[1] - top[1]) * t).round();
    final int b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }
}

void _paintGlow(img.Image image) {
  _paintSoftCircle(
    image,
    cx: 300,
    cy: 250,
    radius: 430,
    color: img.ColorRgba8(150, 235, 212, 46),
  );
  _paintSoftCircle(
    image,
    cx: 820,
    cy: 840,
    radius: 360,
    color: img.ColorRgba8(6, 42, 40, 54),
  );
}

void _paintSoftCircle(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required img.Color color,
}) {
  final int x0 = math.max(0, (cx - radius).floor());
  final int x1 = math.min(image.width - 1, (cx + radius).ceil());
  final int y0 = math.max(0, (cy - radius).floor());
  final int y1 = math.min(image.height - 1, (cy + radius).ceil());
  final double colorAlpha = color.aNormalized.toDouble();

  for (int y = y0; y <= y1; y++) {
    for (int x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double dist = math.sqrt(dx * dx + dy * dy);
      final double t = (1 - dist / radius).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final double falloff = t * t * (3 - 2 * t);
      img.drawPixel(
        image,
        x,
        y,
        color,
        alpha: falloff * colorAlpha,
      );
    }
  }
}

void _paintSymbol(
  img.Image image, {
  required double scale,
  required img.Color accent,
  required bool shadow,
}) {
  const double cx = 512;
  const double cy = 512;
  final double outer = 336 * scale;
  final double thickness = 64 * scale;
  final double inner = outer - thickness;

  if (shadow) {
    _paintRing(
      image,
      cx: cx,
      cy: cy + 10 * scale,
      outer: outer + 10 * scale,
      inner: inner + 10 * scale,
      color: img.ColorRgba8(4, 40, 36, 50),
    );
  }

  _paintRing(
    image,
    cx: cx,
    cy: cy,
    outer: outer,
    inner: inner,
    color: img.ColorRgba8(178, 242, 221, 255),
  );

  final double stroke = 76 * scale;
  final (double, double) p1 = _point(cx, cy, -140 * scale, 10 * scale);
  final (double, double) p2 = _point(cx, cy, -35 * scale, 115 * scale);
  final (double, double) p3 = _point(cx, cy, 165 * scale, -95 * scale);
  final img.Color checkColor = img.ColorRgba8(250, 255, 252, 255);

  _paintCapsule(image, a: p1, b: p2, radius: stroke / 2, color: checkColor);
  _paintCapsule(image, a: p2, b: p3, radius: stroke / 2, color: checkColor);

  final double angle = -math.pi / 4;
  final double orbit = outer - thickness / 2;
  final int bx = (cx + math.cos(angle) * orbit).round();
  final int by = (cy + math.sin(angle) * orbit).round();
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: (44 * scale).round(),
    color: img.ColorRgba8(12, 74, 68, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: (34 * scale).round(),
    color: accent,
    antialias: true,
  );
}

(double, double) _point(double cx, double cy, double dx, double dy) =>
    (cx + dx, cy + dy);

void _paintCapsule(
  img.Image image, {
  required (double, double) a,
  required (double, double) b,
  required double radius,
  required img.Color color,
}) {
  final int x0 = math.max(0, (math.min(a.$1, b.$1) - radius - 1).floor());
  final int x1 =
      math.min(image.width - 1, (math.max(a.$1, b.$1) + radius + 1).ceil());
  final int y0 = math.max(0, (math.min(a.$2, b.$2) - radius - 1).floor());
  final int y1 =
      math.min(image.height - 1, (math.max(a.$2, b.$2) + radius + 1).ceil());
  final double vx = b.$1 - a.$1;
  final double vy = b.$2 - a.$2;
  final double lengthSquared = vx * vx + vy * vy;
  final double colorAlpha = color.aNormalized.toDouble();

  for (int y = y0; y <= y1; y++) {
    for (int x = x0; x <= x1; x++) {
      final double px = x + 0.5 - a.$1;
      final double py = y + 0.5 - a.$2;
      final double t = lengthSquared == 0
          ? 0
          : ((px * vx + py * vy) / lengthSquared).clamp(0.0, 1.0);
      final double dx = px - vx * t;
      final double dy = py - vy * t;
      final double dist = math.sqrt(dx * dx + dy * dy);
      final double coverage =
          (radius + 0.5 - dist).clamp(0.0, 1.0) * colorAlpha;
      if (coverage <= 0) continue;
      img.drawPixel(image, x, y, color, alpha: coverage);
    }
  }
}

void _paintRing(
  img.Image image, {
  required double cx,
  required double cy,
  required double outer,
  required double inner,
  required img.Color color,
}) {
  final int x0 = math.max(0, (cx - outer - 1).floor());
  final int x1 = math.min(image.width - 1, (cx + outer + 1).ceil());
  final int y0 = math.max(0, (cy - outer - 1).floor());
  final int y1 = math.min(image.height - 1, (cy + outer + 1).ceil());
  final double colorAlpha = color.aNormalized.toDouble();

  for (int y = y0; y <= y1; y++) {
    for (int x = x0; x <= x1; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double dist = math.sqrt(dx * dx + dy * dy);
      final double outerCoverage = (outer + 0.5 - dist).clamp(0.0, 1.0);
      final double innerCoverage = (dist - inner + 0.5).clamp(0.0, 1.0);
      final double coverage = outerCoverage * innerCoverage * colorAlpha;
      if (coverage <= 0) continue;
      img.drawPixel(image, x, y, color, alpha: coverage);
    }
  }
}
