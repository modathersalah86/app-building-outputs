import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _center = _size ~/ 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final _Palette palette = _paletteFor('$name|$style');

  final img.Image icon = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(icon, palette);
  _paintSymbol(icon, palette, foregroundOnly: false);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintSymbol(foreground, palette, foregroundOnly: true);

  final Directory output = Directory('assets/icon');
  if (!output.existsSync()) {
    output.createSync(recursive: true);
  }
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for $name ($style).');
}

int _stableHash(String value) {
  int hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

_Palette _paletteFor(String seed) {
  final List<_Palette> palettes = <_Palette>[
    _Palette(
      img.ColorRgba8(8, 63, 63, 255),
      img.ColorRgba8(3, 32, 32, 255),
      img.ColorRgba8(22, 94, 94, 255),
      img.ColorRgba8(116, 226, 219, 255),
      img.ColorRgba8(244, 255, 254, 255),
    ),
    _Palette(
      img.ColorRgba8(10, 51, 45, 255),
      img.ColorRgba8(4, 26, 23, 255),
      img.ColorRgba8(20, 84, 72, 255),
      img.ColorRgba8(104, 224, 186, 255),
      img.ColorRgba8(246, 255, 251, 255),
    ),
    _Palette(
      img.ColorRgba8(18, 66, 52, 255),
      img.ColorRgba8(8, 32, 25, 255),
      img.ColorRgba8(38, 104, 82, 255),
      img.ColorRgba8(126, 226, 177, 255),
      img.ColorRgba8(247, 255, 251, 255),
    ),
    _Palette(
      img.ColorRgba8(48, 62, 36, 255),
      img.ColorRgba8(24, 33, 17, 255),
      img.ColorRgba8(72, 92, 54, 255),
      img.ColorRgba8(190, 226, 138, 255),
      img.ColorRgba8(252, 255, 244, 255),
    ),
    _Palette(
      img.ColorRgba8(18, 55, 69, 255),
      img.ColorRgba8(8, 28, 36, 255),
      img.ColorRgba8(35, 85, 105, 255),
      img.ColorRgba8(128, 216, 232, 255),
      img.ColorRgba8(246, 253, 255, 255),
    ),
  ];
  return palettes[_stableHash(seed) % palettes.length];
}

void _paintBackground(img.Image image, _Palette palette) {
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final img.ColorRgba8 color = img.ColorRgba8(
      _lerp(palette.backgroundTop.r, palette.backgroundBottom.r, t),
      _lerp(palette.backgroundTop.g, palette.backgroundBottom.g, t),
      _lerp(palette.backgroundTop.b, palette.backgroundBottom.b, t),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
      alphaBlend: false,
    );
  }

  final img.ColorRgba8 glow = img.ColorRgba8(
    palette.accent.r.toInt(),
    palette.accent.g.toInt(),
    palette.accent.b.toInt(),
    20,
  );
  img.fillCircle(
    image,
    x: _center,
    y: 420,
    radius: 390,
    color: glow,
    antialias: true,
  );
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required bool foregroundOnly,
}) {
  final int ringRadius = 286;
  final int ringThickness = 60;
  final int ringCenterY = _center;

  final img.ColorRgba8 track = foregroundOnly
      ? _mix(palette.track, palette.accent, 0.55)
      : palette.track;

  _paintArc(
    image,
    cx: _center,
    cy: ringCenterY,
    radius: ringRadius,
    thickness: ringThickness,
    start: 0,
    sweep: math.pi * 2,
    color: track,
  );
  _paintArc(
    image,
    cx: _center,
    cy: ringCenterY,
    radius: ringRadius,
    thickness: ringThickness,
    start: -math.pi / 2,
    sweep: math.pi * 2 * 0.74,
    color: palette.accent,
  );

  final img.ColorRgba8 outline = img.ColorRgba8(
    palette.backgroundBottom.r.toInt(),
    palette.backgroundBottom.g.toInt(),
    palette.backgroundBottom.b.toInt(),
    255,
  );
  const List<(int, int)> checkPoints = <(int, int)>[
    (388, 516),
    (486, 616),
    (668, 392),
  ];
  _paintStroke(image, checkPoints, 92, outline);
  _paintStroke(image, checkPoints, 62, palette.symbol);
}

void _paintArc(
  img.Image image, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required double start,
  required double sweep,
  required img.Color color,
}) {
  final int steps = math.max(24, (radius * sweep / 3).round());
  final int capRadius = thickness ~/ 2;
  for (int i = 0; i <= steps; i++) {
    final double angle = start + sweep * (i / steps);
    final int x = (cx + math.cos(angle) * radius).round();
    final int y = (cy + math.sin(angle) * radius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}

void _paintStroke(
  img.Image image,
  List<(int, int)> points,
  int thickness,
  img.Color color,
) {
  final int radius = thickness ~/ 2;
  for (int i = 0; i < points.length - 1; i++) {
    final (int x1, int y1) = points[i];
    final (int x2, int y2) = points[i + 1];
    final double distance =
        math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
    final int steps = math.max(1, (distance / 2).ceil());
    for (int step = 0; step <= steps; step++) {
      final double t = step / steps;
      final int x = (x1 + (x2 - x1) * t).round();
      final int y = (y1 + (y2 - y1) * t).round();
      img.fillCircle(
        image,
        x: x,
        y: y,
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}

int _lerp(num a, num b, double t) =>
    (a + (b - a) * t).round().clamp(0, 255).toInt();

img.ColorRgba8 _mix(img.Color a, img.Color b, double t) => img.ColorRgba8(
      _lerp(a.r, b.r, t),
      _lerp(a.g, b.g, t),
      _lerp(a.b, b.b, t),
      255,
    );

class _Palette {
  const _Palette(
    this.backgroundTop,
    this.backgroundBottom,
    this.track,
    this.accent,
    this.symbol,
  );

  final img.ColorRgba8 backgroundTop;
  final img.ColorRgba8 backgroundBottom;
  final img.ColorRgba8 track;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 symbol;
}
