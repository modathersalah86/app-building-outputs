import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.badge,
    required this.mark,
    required this.spark,
  });

  final int bgTop;
  final int bgBottom;
  final int badge;
  final int mark;
  final int spark;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0xFF00363A,
    bgBottom: 0xFF007A7E,
    badge: 0xFFF3FBF9,
    mark: 0xFF005B5F,
    spark: 0xFF7FE3D9,
  ),
  _Palette(
    bgTop: 0xFF0B2E4A,
    bgBottom: 0xFF1C5D86,
    badge: 0xFFF4FAFF,
    mark: 0xFF14496B,
    spark: 0xFF9AD6F5,
  ),
  _Palette(
    bgTop: 0xFF0B5142,
    bgBottom: 0xFF12856B,
    badge: 0xFFFFFCF2,
    mark: 0xFF0B5A48,
    spark: 0xFFFFD66B,
  ),
  _Palette(
    bgTop: 0xFF2A1B57,
    bgBottom: 0xFF4E3B9A,
    badge: 0xFFF7F4FF,
    mark: 0xFF3B2B7A,
    spark: 0xFFFFC857,
  ),
];

const int _size = 1024;
const int _center = 512;

img.ColorRgba8 _color(int argb) => img.ColorRgba8(
      (argb >> 16) & 0xFF,
      (argb >> 8) & 0xFF,
      argb & 0xFF,
      (argb >> 24) & 0xFF,
    );

img.ColorRgba8 _lerp(int a, int b, double t) {
  int channel(int shift) {
    final from = (a >> shift) & 0xFF;
    final to = (b >> shift) & 0xFF;
    return (from + (to - from) * t).round();
  }

  return img.ColorRgba8(
    channel(16),
    channel(8),
    channel(0),
    channel(24),
  );
}

_Palette _paletteFor(String name, String style) {
  final key = '$name $style'.toLowerCase();
  if (key.contains('playful')) return _palettes[2];
  if (key.contains('bold')) return _palettes[3];
  if (key.contains('calm')) return _palettes[1];
  if (key.contains('modern') || key.contains('material')) {
    return _palettes[0];
  }
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }
  return _palettes[hash % _palettes.length];
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final vx = bx - ax;
  final vy = by - ay;
  final wx = px - ax;
  final wy = py - ay;
  final lengthSquared = vx * vx + vy * vy;
  final t = lengthSquared == 0
      ? 0.0
      : ((wx * vx + wy * vy) / lengthSquared).clamp(0.0, 1.0).toDouble();
  final dx = px - (ax + t * vx);
  final dy = py - (ay + t * vy);
  return math.sqrt(dx * dx + dy * dy);
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required int argb,
}) {
  final color = _color(argb);
  final halfWidth = 37 * scale;

  final p1x = cx - 142 * scale;
  final p1y = cy + 10 * scale;
  final p2x = cx - 44 * scale;
  final p2y = cy + 108 * scale;
  final p3x = cx + 158 * scale;
  final p3y = cy - 120 * scale;

  final minX = math.max(0, (p1x - halfWidth - 3).floor());
  final maxX = math.min(image.width - 1, (p3x + halfWidth + 3).ceil());
  final minY = math.min(
    image.height - 1,
    (p3y - halfWidth - 3).floor(),
  );
  final maxY = math.max(0, (p2y + halfWidth + 3).ceil());

  for (var y = math.max(0, minY); y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5;
      final py = y + 0.5;
      final d1 = _distanceToSegment(px, py, p1x, p1y, p2x, p2y);
      final d2 = _distanceToSegment(px, py, p2x, p2y, p3x, p3y);
      final distance = math.min(d1, d2);
      final coverage = (halfWidth - distance + 0.5).clamp(0.0, 1.0).toDouble();
      if (coverage <= 0) continue;
      img.drawPixel(
        image,
        x,
        y,
        color,
        alpha: coverage,
        blend: img.BlendMode.alpha,
      );
    }
  }
}

void _drawBadge(
  img.Image image, {
  required int radius,
  required int argb,
}) {
  img.fillCircle(
    image,
    x: _center,
    y: _center + 18,
    radius: radius + 6,
    color: _color(0x33000000),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: radius,
    color: _color(argb),
    antialias: true,
  );
}

img.Image _buildForeground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  const radius = 310;
  _drawBadge(image, radius: radius, argb: palette.badge);
  _drawCheck(
    image,
    cx: _center,
    cy: _center,
    scale: radius / 300,
    argb: palette.mark,
  );
  return image;
}

img.Image _buildIcon(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _lerp(palette.bgTop, palette.bgBottom, t),
    );
  }

  img.fillCircle(
    image,
    x: 900,
    y: 120,
    radius: 370,
    color: _color(0x16FFFFFF),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 110,
    y: 960,
    radius: 300,
    color: _color(0x10FFFFFF),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: _center + 250,
    y: _center - 250,
    radius: 24,
    color: _color(palette.spark),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center + 306,
    y: _center - 250,
    radius: 13,
    color: _color(0xCCFFFFFF),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center - 250,
    y: _center + 250,
    radius: 16,
    color: _color(0x99FFFFFF),
    antialias: true,
  );

  const radius = 300;
  _drawBadge(image, radius: radius, argb: palette.badge);
  _drawCheck(
    image,
    cx: _center,
    cy: _center,
    scale: radius / 300,
    argb: palette.mark,
  );
  return image;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 8';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(name, style);

  final outDir = Directory('assets/icon')..createSync(recursive: true);
  final icon = _buildIcon(palette);
  final foreground = _buildForeground(palette);

  final iconFile = File('${outDir.path}/app_icon.png');
  final foregroundFile = File('${outDir.path}/app_icon_foreground.png');

  iconFile.writeAsBytesSync(img.encodePng(icon, level: 6));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground, level: 6));

  print('Generated ${iconFile.path} and ${foregroundFile.path} for "$name" ($style).');
}
