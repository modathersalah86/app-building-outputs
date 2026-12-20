import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;

final img.ColorRgba8 _bgStart = img.ColorRgba8(5, 48, 41, 255);
final img.ColorRgba8 _bgEnd = img.ColorRgba8(13, 111, 88, 255);
final img.ColorRgba8 _card = img.ColorRgba8(247, 251, 243, 255);
final img.ColorRgba8 _primary = img.ColorRgba8(10, 107, 84, 255);
final img.ColorRgba8 _ink = img.ColorRgba8(20, 55, 47, 255);
final img.ColorRgba8 _muted = img.ColorRgba8(158, 184, 172, 255);
final img.ColorRgba8 _white = img.ColorRgba8(250, 253, 247, 255);
final img.ColorRgba8 _amber = img.ColorRgba8(244, 184, 75, 255);
final img.ColorRgba8 _coral = img.ColorRgba8(255, 142, 104, 255);
final img.ColorRgba8 _lilac = img.ColorRgba8(170, 146, 250, 255);

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];
  final int hash = _stableHash('$name|$style');
  final img.ColorRgba8 accent = _pickAccent(style, hash);

  final img.Image appIcon = _buildIcon(
    accent: accent,
    hash: hash,
    opaqueBackground: true,
  );
  final img.Image foreground = _buildIcon(
    accent: accent,
    hash: hash,
    opaqueBackground: false,
  );

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);
  final File appIconFile = File('${outputDir.path}/app_icon.png');
  final File foregroundFile = File(
    '${outputDir.path}/app_icon_foreground.png',
  );

  appIconFile.writeAsBytesSync(img.encodePng(appIcon));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote ${appIconFile.path}');
  stdout.writeln('Wrote ${foregroundFile.path}');
}

int _stableHash(String input) {
  int hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _pickAccent(String style, int hash) {
  final String normalized = style.toLowerCase();
  if (normalized.contains('modern') ||
      normalized.contains('material') ||
      normalized.contains('m3')) {
    return _amber;
  }
  final List<img.ColorRgba8> accents = <img.ColorRgba8>[
    _amber,
    _coral,
    _lilac,
  ];
  return accents[hash % accents.length];
}

img.Image _buildIcon({
  required img.ColorRgba8 accent,
  required int hash,
  required bool opaqueBackground,
}) {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: opaqueBackground ? 3 : 4,
  );

  if (opaqueBackground) {
    _paintGradientBackground(image);
    _paintBackgroundShapes(image, accent, hash);
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  _paintChecklistSymbol(
    image,
    accent: accent,
    shadowAlpha: opaqueBackground ? 72 : 52,
  );
  return image;
}

void _paintGradientBackground(img.Image image) {
  for (int y = 0; y < _canvas; y++) {
    for (int x = 0; x < _canvas; x++) {
      final double raw = (x + y) / (2 * (_canvas - 1));
      final double t = raw * raw * (3 - 2 * raw);
      image.setPixelRgb(
        x,
        y,
        _lerp(_bgStart.r, _bgEnd.r, t),
        _lerp(_bgStart.g, _bgEnd.g, t),
        _lerp(_bgStart.b, _bgEnd.b, t),
      );
    }
  }
}

num _lerp(num a, num b, double t) => a + (b - a) * t;

void _paintBackgroundShapes(img.Image image, img.ColorRgba8 accent, int hash) {
  final int drift = (hash % 41) - 20;

  img.fillCircle(
    image,
    x: 862 + drift,
    y: 122,
    radius: 286,
    color: img.ColorRgba8(174, 240, 212, 20),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 116 + (drift ~/ 2),
    y: 924,
    radius: 320,
    color: img.ColorRgba8(174, 240, 212, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 884 - drift,
    y: 824,
    radius: 146,
    color: img.ColorRgba8(
        accent.r.toInt(), accent.g.toInt(), accent.b.toInt(), 30),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 166,
    y: 168 + (drift ~/ 3),
    radius: 26,
    color: img.ColorRgba8(
        accent.r.toInt(), accent.g.toInt(), accent.b.toInt(), 235),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 112,
    y: 238 + (drift ~/ 3),
    radius: 12,
    color: img.ColorRgba8(247, 251, 243, 150),
    antialias: true,
  );
}

void _paintChecklistSymbol(
  img.Image image, {
  required img.ColorRgba8 accent,
  required int shadowAlpha,
}) {
  // Soft shadow keeps the card lifted off the brand background.
  img.fillRect(
    image,
    x1: 250,
    y1: 262,
    x2: 798,
    y2: 810,
    radius: 142,
    color: img.ColorRgba8(2, 30, 25, shadowAlpha),
  );

  // An expressive accent dot peeks out behind the top-right corner.
  img.fillCircle(
    image,
    x: 752,
    y: 276,
    radius: 66,
    color: accent,
    antialias: true,
  );

  // The rounded checklist card.
  img.fillRect(
    image,
    x1: 240,
    y1: 240,
    x2: 784,
    y2: 784,
    radius: 136,
    color: _card,
  );

  // Row 1: finished morning habit.
  img.fillCircle(
    image,
    x: 378,
    y: 372,
    radius: 62,
    color: _primary,
    antialias: true,
  );
  _drawCheck(image, cx: 378, cy: 372, color: _white);
  _drawLinePill(image, cy: 372, endX: 696, color: _ink);

  // Row 2: finished habit with the warm accent.
  img.fillCircle(
    image,
    x: 378,
    y: 512,
    radius: 62,
    color: accent,
    antialias: true,
  );
  _drawCheck(image, cx: 378, cy: 512, color: _ink);
  _drawLinePill(image, cy: 512, endX: 628, color: _ink);

  // Row 3: still open, waiting to be checked off.
  img.fillCircle(
    image,
    x: 378,
    y: 652,
    radius: 62,
    color: _primary,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 378,
    y: 652,
    radius: 43,
    color: _card,
    antialias: true,
  );
  _drawLinePill(image, cy: 652, endX: 574, color: _muted);
}

void _drawLinePill(
  img.Image image, {
  required int cy,
  required int endX,
  required img.ColorRgba8 color,
}) {
  img.fillRect(
    image,
    x1: 478,
    y1: cy - 21,
    x2: endX,
    y2: cy + 21,
    radius: 21,
    color: color,
  );
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required img.ColorRgba8 color,
}) {
  const double thickness = 20;
  final int startX = cx - 29;
  final int startY = cy;
  final int cornerX = cx - 7;
  final int cornerY = cy + 22;
  final int endX = cx + 35;
  final int endY = cy - 23;

  img.drawLine(
    image,
    x1: startX,
    y1: startY,
    x2: cornerX,
    y2: cornerY,
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: cornerX,
    y1: cornerY,
    x2: endX,
    y2: endY,
    color: color,
    thickness: thickness,
  );

  // Round the caps and the elbow of the check mark.
  final int capRadius = (thickness / 2).round();
  for (final ({int x, int y}) point in <({int x, int y})>[
    (x: startX, y: startY),
    (x: cornerX, y: cornerY),
    (x: endX, y: endY),
  ]) {
    img.fillCircle(
      image,
      x: point.x,
      y: point.y,
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}
