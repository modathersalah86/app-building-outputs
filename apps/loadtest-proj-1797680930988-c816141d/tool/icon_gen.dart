import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _center = 512;

class _Palette {
  const _Palette({
    required this.background,
    required this.toneLight,
    required this.toneDark,
    required this.accent,
    required this.check,
    required this.dot,
    required this.dotMuted,
  });

  final List<int> background;
  final List<int> toneLight;
  final List<int> toneDark;
  final List<int> accent;
  final List<int> check;
  final List<int> dot;
  final List<int> dotMuted;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: <int>[26, 61, 47],
    toneLight: <int>[44, 92, 73],
    toneDark: <int>[18, 47, 36],
    accent: <int>[242, 193, 78],
    check: <int>[28, 70, 54],
    dot: <int>[44, 101, 79],
    dotMuted: <int>[155, 184, 168],
  ),
  _Palette(
    background: <int>[21, 58, 61],
    toneLight: <int>[34, 84, 84],
    toneDark: <int>[14, 44, 46],
    accent: <int>[245, 166, 94],
    check: <int>[20, 62, 64],
    dot: <int>[38, 94, 93],
    dotMuted: <int>[151, 185, 181],
  ),
  _Palette(
    background: <int>[31, 66, 49],
    toneLight: <int>[52, 99, 75],
    toneDark: <int>[22, 52, 37],
    accent: <int>[236, 177, 88],
    check: <int>[31, 72, 53],
    dot: <int>[48, 104, 78],
    dotMuted: <int>[159, 187, 168],
  ),
];

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _color(List<int> rgb, [int alpha = 255]) =>
    img.ColorRgba8(rgb[0], rgb[1], rgb[2], alpha);

double _distanceToSegment(
  double px,
  double py,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  if (lengthSquared == 0) {
    final ex = px - x1;
    final ey = py - y1;
    return math.sqrt(ex * ex + ey * ey);
  }
  final t = (((px - x1) * dx + (py - y1) * dy) / lengthSquared).clamp(
    0.0,
    1.0,
  );
  final closestX = x1 + t * dx;
  final closestY = y1 + t * dy;
  final ex = px - closestX;
  final ey = py - closestY;
  return math.sqrt(ex * ex + ey * ey);
}

/// Draws a round-capped capsule with a soft, anti-aliased edge.
void _drawCapsule(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double radius,
  required List<int> rgb,
}) {
  final color = _color(rgb);
  final minX = math.max(0, (math.min(x1, x2) - radius - 2).floor());
  final maxX = math.min(
    image.width - 1,
    (math.max(x1, x2) + radius + 2).ceil(),
  );
  final minY = math.max(0, (math.min(y1, y2) - radius - 2).floor());
  final maxY = math.min(
    image.height - 1,
    (math.max(y1, y2) + radius + 2).ceil(),
  );

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final distance = _distanceToSegment(
        x + 0.5,
        y + 0.5,
        x1,
        y1,
        x2,
        y2,
      );
      final coverage = (radius - distance + 0.5).clamp(0.0, 1.0);
      if (coverage <= 0) continue;

      final dst = image.getPixel(x, y);
      final dstAlpha = dst.a.toDouble() / 255.0;
      final outAlpha = coverage + dstAlpha * (1.0 - coverage);
      final outR =
          (color.r * coverage + dst.r * dstAlpha * (1.0 - coverage)) /
          outAlpha;
      final outG =
          (color.g * coverage + dst.g * dstAlpha * (1.0 - coverage)) /
          outAlpha;
      final outB =
          (color.b * coverage + dst.b * dstAlpha * (1.0 - coverage)) /
          outAlpha;

      image.setPixelRgba(
        x,
        y,
        outR.round().clamp(0, 255),
        outG.round().clamp(0, 255),
        outB.round().clamp(0, 255),
        (outAlpha * 255).round().clamp(0, 255),
      );
    }
  }
}

void _drawBackground(img.Image image, _Palette palette) {
  img.fill(image, color: _color(palette.background));

  img.fillCircle(
    image,
    x: 908,
    y: 86,
    radius: 404,
    color: _color(palette.toneLight),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 98,
    y: 956,
    radius: 356,
    color: _color(palette.toneDark),
    antialias: true,
  );

  final arcColor = _color(palette.toneLight, 120);
  img.drawCircle(
    image,
    x: _center,
    y: _center,
    radius: 470,
    color: arcColor,
    antialias: true,
  );
}

void _drawSymbol(img.Image image, _Palette palette) {
  const cream = <int>[247, 246, 238];

  // Golden outer disk, cream inner disk, bold check: a daily check-in mark.
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 326,
    color: _color(palette.accent),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 280,
    color: _color(cream),
    antialias: true,
  );

  const start = math.Point<double>(404, 508);
  const corner = math.Point<double>(486, 594);
  const end = math.Point<double>(622, 430);

  _drawCapsule(
    image,
    x1: start.x,
    y1: start.y,
    x2: corner.x,
    y2: corner.y,
    radius: 31,
    rgb: palette.check,
  );
  _drawCapsule(
    image,
    x1: corner.x,
    y1: corner.y,
    x2: end.x,
    y2: end.y,
    radius: 31,
    rgb: palette.check,
  );

  // Three small tracker dots below the tick.
  img.fillCircle(
    image,
    x: 452,
    y: 636,
    radius: 11,
    color: _color(palette.dot),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 636,
    radius: 11,
    color: _color(palette.dot),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 572,
    y: 636,
    radius: 11,
    color: _color(palette.dotMuted),
    antialias: true,
  );
}

String _projectRoot() {
  final scriptFile = File.fromUri(Platform.script);
  final scriptDir = scriptFile.parent;
  final segments = scriptDir.path
      .split(Platform.pathSeparator)
      .where((String segment) => segment.isNotEmpty)
      .toList();
  if (segments.isNotEmpty && segments.last == 'tool') {
    return scriptDir.parent.path;
  }
  return Directory.current.path;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _palettes[_stableHash('$name|$style') % _palettes.length];

  final full = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _drawBackground(full, palette);
  _drawSymbol(full, palette);

  final foreground = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette);

  final outputDir = Directory(
    '${_projectRoot()}${Platform.pathSeparator}assets'
    '${Platform.pathSeparator}icon',
  );
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  File('${outputDir.path}${Platform.pathSeparator}app_icon.png')
      .writeAsBytesSync(img.encodePng(full, level: 6));
  File(
    '${outputDir.path}${Platform.pathSeparator}app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Generated launcher icons for $name ($style).');
}
