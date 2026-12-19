// Generates the launcher icon for Load Test 29.
//
// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
//
// The artwork is drawn procedurally with supersampled primitives from
// package:image, so the same arguments always produce identical PNGs:
//   assets/icon/app_icon.png             1024x1024, fully opaque
//   assets/icon/app_icon_foreground.png  1024x1024, transparent, symbol kept
//                                        inside the central 66% adaptive zone

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _logicalSize = 1024;
const int _supersample = 2;
const int _canvasSize = _logicalSize * _supersample;

img.ColorRgba8 _c(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

/// Maps 1024-space design coordinates onto a supersampled canvas.
class _Mapper {
  const _Mapper({required this.scale, required this.offset});

  final double scale;
  final double offset;

  int px(num value) => ((value * scale + offset) * _supersample).round();
  int len(num value) => (value * scale * _supersample).round();
  double rawLen(num value) => value * scale * _supersample;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }
  final String appName = args[0];
  final String style = args[1];

  // Full-bleed icon: teal gradient, soft tonal shapes, then the checklist.
  final img.Image full = _buildBackground();
  _drawSymbol(full, scale: 1.0, offset: 0.0, includeShadow: true);
  final img.Image icon = img.copyResize(
    full,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );

  // Adaptive foreground: only the symbol, scaled around the canvas center so
  // every painted pixel (including the soft shadow) stays in the safe zone.
  const double foregroundScale = 0.9;
  const double foregroundOffset = _logicalSize * (1 - foregroundScale) / 2;
  final img.Image foregroundLayer = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foregroundLayer, color: _c(0, 0, 0, 0));
  _drawSymbol(
    foregroundLayer,
    scale: foregroundScale,
    offset: foregroundOffset,
    includeShadow: true,
  );
  final img.Image foreground = img.copyResize(
    foregroundLayer,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );

  _verifyOpaque(icon);
  final String bounds = _verifyForegroundSafeZone(foreground);

  final Directory outputDir = Directory('assets/icon')
    ..createSync(
      recursive: true,
    );
  File(
    '${outputDir.path}/app_icon.png',
  ).writeAsBytesSync(img.encodePng(icon, level: 6));
  File(
    '${outputDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout
    ..writeln('Generated launcher icons for "$appName" (style: $style).')
    ..writeln('  ${outputDir.path}/app_icon.png (1024x1024, opaque)')
    ..writeln(
      '  ${outputDir.path}/app_icon_foreground.png '
      '(1024x1024, transparent, symbol bounds $bounds)',
    );
}

img.Image _buildBackground() {
  final img.Image image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  // Vertical tonal gradient: deep pine teal at the top to emerald at the base.
  const int topR = 9, topG = 67, topB = 61;
  const int bottomR = 30, bottomG = 158, bottomB = 123;
  for (var y = 0; y < _canvasSize; y++) {
    final double t = y / (_canvasSize - 1);
    final double eased = t * 0.45 + (t * t * (3 - 2 * t)) * 0.55;
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: _c(
        (topR + (bottomR - topR) * eased).round(),
        (topG + (bottomG - topG) * eased).round(),
        (topB + (bottomB - topB) * eased).round(),
      ),
    );
  }

  const _Mapper m = _Mapper(scale: 1.0, offset: 0.0);
  // Large, quiet tonal shapes give the flat icon some depth.
  img.fillCircle(
    image,
    x: m.px(908),
    y: m.px(126),
    radius: m.len(332),
    color: _c(186, 247, 224, 32),
  );
  img.fillCircle(
    image,
    x: m.px(76),
    y: m.px(950),
    radius: m.len(310),
    color: _c(3, 38, 34, 72),
  );
  // Warm accent dots echo the amber check on the card.
  img.fillCircle(
    image,
    x: m.px(860),
    y: m.px(204),
    radius: m.len(46),
    color: _c(255, 193, 94, 242),
  );
  img.fillCircle(
    image,
    x: m.px(152),
    y: m.px(802),
    radius: m.len(26),
    color: _c(255, 246, 228, 208),
  );
  return image;
}

void _drawSymbol(
  img.Image canvas, {
  required double scale,
  required double offset,
  required bool includeShadow,
}) {
  final _Mapper m = _Mapper(scale: scale, offset: offset);

  const int cardX1 = 252;
  const int cardY1 = 202;
  const int cardX2 = 772;
  const int cardY2 = 822;
  const double cardRadius = 118;

  if (includeShadow) {
    // Two stacked soft shadow layers, both fully inside the adaptive safe zone.
    img.fillRect(
      canvas,
      x1: m.px(cardX1 - 22),
      y1: m.px(cardY1 + 6),
      x2: m.px(cardX2 + 22),
      y2: m.px(cardY2 + 50),
      radius: m.rawLen(cardRadius + 22),
      color: _c(2, 30, 26, 44),
    );
    img.fillRect(
      canvas,
      x1: m.px(cardX1 - 6),
      y1: m.px(cardY1 + 12),
      x2: m.px(cardX2 + 6),
      y2: m.px(cardY2 + 20),
      radius: m.rawLen(cardRadius + 6),
      color: _c(2, 30, 26, 64),
    );
  }

  // Warm cream checklist card.
  img.fillRect(
    canvas,
    x1: m.px(cardX1),
    y1: m.px(cardY1),
    x2: m.px(cardX2),
    y2: m.px(cardY2),
    radius: m.rawLen(cardRadius),
    color: _c(255, 249, 238),
  );

  // Three checklist rows: two completed in teal, the last in warm amber.
  const List<int> rowCenters = <int>[354, 512, 670];
  const List<int> barEnds = <int>[704, 676, 634];
  for (var i = 0; i < rowCenters.length; i++) {
    final int cy = rowCenters[i];
    final bool accent = i == rowCenters.length - 1;

    img.fillCircle(
      canvas,
      x: m.px(384),
      y: m.px(cy),
      radius: m.len(56),
      color: accent ? _c(255, 184, 77) : _c(14, 111, 90),
    );

    // Rounded placeholder line for the habit name.
    img.fillRect(
      canvas,
      x1: m.px(490),
      y1: m.px(cy - 22),
      x2: m.px(barEnds[i]),
      y2: m.px(cy + 22),
      radius: m.rawLen(22),
      color: accent ? _c(184, 218, 207) : _c(140, 195, 178),
    );

    final img.Color checkColor = accent ? _c(7, 59, 50) : _c(255, 255, 255);
    _stroke(
      canvas,
      m,
      <List<int>>[
        <int>[354, cy + 1],
        <int>[374, cy + 21],
        <int>[412, cy - 21],
      ],
      width: 25,
      color: checkColor,
    );
  }
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

/// Draws a round-capped polyline by rasterizing the union of capsules with an
/// analytic distance field. This avoids seams that thick line primitives can
/// leave at some angles.
void _stroke(
  img.Image canvas,
  _Mapper m,
  List<List<int>> points, {
  required double width,
  required img.Color color,
}) {
  if (points.length < 2 || width <= 0) {
    return;
  }
  final List<_Point> centers = <_Point>[
    for (final List<int> point in points)
      _Point(m.px(point[0]).toDouble(), m.px(point[1]).toDouble()),
  ];
  final double radius = m.rawLen(width / 2);

  double minX = double.infinity;
  double minY = double.infinity;
  double maxX = -double.infinity;
  double maxY = -double.infinity;
  for (final _Point point in centers) {
    minX = math.min(minX, point.x - radius - 1);
    minY = math.min(minY, point.y - radius - 1);
    maxX = math.max(maxX, point.x + radius + 1);
    maxY = math.max(maxY, point.y + radius + 1);
  }
  final int xStart = math.max(0, minX.floor());
  final int xEnd = math.min(canvas.width - 1, maxX.ceil());
  final int yStart = math.max(0, minY.floor());
  final int yEnd = math.min(canvas.height - 1, maxY.ceil());

  for (int y = yStart; y <= yEnd; y++) {
    for (int x = xStart; x <= xEnd; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      double distance = double.infinity;
      for (int i = 0; i < centers.length - 1; i++) {
        final double candidate = _segmentDistance(
          px,
          py,
          centers[i],
          centers[i + 1],
        );
        if (candidate < distance) {
          distance = candidate;
        }
      }
      final double coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) {
        img.drawPixel(canvas, x, y, color, alpha: coverage);
      }
    }
  }
}

double _segmentDistance(
  double px,
  double py,
  _Point start,
  _Point end,
) {
  final double dx = end.x - start.x;
  final double dy = end.y - start.y;
  final double lengthSquared = dx * dx + dy * dy;
  double t = 0;
  if (lengthSquared > 0) {
    t = ((px - start.x) * dx + (py - start.y) * dy) / lengthSquared;
    t = t.clamp(0.0, 1.0);
  }
  final double cx = start.x + t * dx;
  final double cy = start.y + t * dy;
  final double ex = px - cx;
  final double ey = py - cy;
  return math.sqrt(ex * ex + ey * ey);
}

void _verifyOpaque(img.Image icon) {
  for (final img.Pixel pixel in icon) {
    if (pixel.a != 255) {
      throw StateError('app_icon.png must be fully opaque');
    }
  }
}

String _verifyForegroundSafeZone(img.Image foreground) {
  int minX = _logicalSize;
  int minY = _logicalSize;
  int maxX = -1;
  int maxY = -1;
  for (final img.Pixel pixel in foreground) {
    if (pixel.a > 0) {
      if (pixel.x < minX) minX = pixel.x;
      if (pixel.x > maxX) maxX = pixel.x;
      if (pixel.y < minY) minY = pixel.y;
      if (pixel.y > maxY) maxY = pixel.y;
    }
  }
  // Central 66% of 1024 px: x and y must sit within [174.08, 849.92].
  const int safeMin = 175;
  const int safeMax = 849;
  if (minX < safeMin || minY < safeMin || maxX > safeMax || maxY > safeMax) {
    throw StateError(
      'Foreground symbol leaves the central 66% safe zone: '
      '($minX, $minY) to ($maxX, $maxY)',
    );
  }
  return '($minX, $minY)-($maxX, $maxY)';
}
