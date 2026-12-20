import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.card,
    required this.ink,
    required this.pill,
    required this.accent,
  });

  final img.Color backgroundStart;
  final img.Color backgroundEnd;
  final img.Color card;
  final img.Color ink;
  final img.Color pill;
  final img.Color accent;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    backgroundStart: img.ColorRgb8(67, 56, 202),
    backgroundEnd: img.ColorRgb8(124, 58, 237),
    card: img.ColorRgb8(248, 250, 252),
    ink: img.ColorRgb8(49, 46, 129),
    pill: img.ColorRgb8(199, 210, 254),
    accent: img.ColorRgb8(52, 211, 153),
  ),
  _Palette(
    backgroundStart: img.ColorRgb8(6, 95, 70),
    backgroundEnd: img.ColorRgb8(13, 148, 136),
    card: img.ColorRgb8(240, 253, 250),
    ink: img.ColorRgb8(19, 78, 74),
    pill: img.ColorRgb8(153, 246, 228),
    accent: img.ColorRgb8(251, 191, 36),
  ),
  _Palette(
    backgroundStart: img.ColorRgb8(30, 58, 138),
    backgroundEnd: img.ColorRgb8(37, 99, 235),
    card: img.ColorRgb8(239, 246, 255),
    ink: img.ColorRgb8(30, 58, 138),
    pill: img.ColorRgb8(191, 219, 254),
    accent: img.ColorRgb8(251, 113, 133),
  ),
  _Palette(
    backgroundStart: img.ColorRgb8(88, 28, 135),
    backgroundEnd: img.ColorRgb8(192, 38, 211),
    card: img.ColorRgb8(253, 244, 255),
    ink: img.ColorRgb8(88, 28, 135),
    pill: img.ColorRgb8(233, 213, 255),
    accent: img.ColorRgb8(56, 189, 248),
  ),
];

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 36-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _palettes[_stableHash('$name|$style') % _palettes.length];

  final img.Image appIcon = _background(palette);
  _drawSymbol(appIcon, palette);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(appIcon));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated icon for "$name" ($style) in assets/icon/.',
  );
}

img.Image _background(_Palette palette) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  for (int y = 0; y < _size; y++) {
    final img.Color row = _mix(
      palette.backgroundStart,
      palette.backgroundEnd,
      y / (_size - 1),
    );
    img.fillRect(image, x1: 0, y1: y, x2: _size - 1, y2: y, color: row);
  }

  img.fillCircle(
    image,
    x: 824,
    y: 168,
    radius: 250,
    color: img.ColorRgba8(255, 255, 255, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 152,
    y: 888,
    radius: 300,
    color: img.ColorRgba8(15, 23, 42, 24),
    antialias: true,
  );

  return image;
}

void _drawSymbol(img.Image image, _Palette palette) {
  _roundedRect(
    image,
    246,
    234,
    774,
    762,
    88,
    img.ColorRgba8(15, 23, 42, 60),
  );

  _roundedRect(image, 232, 220, 760, 748, 88, palette.card);

  const List<int> rowY = <int>[360, 484, 608];
  for (int i = 0; i < rowY.length; i++) {
    final int y = rowY[i];
    final bool done = i < 2;

    _roundedRect(
      image,
      392,
      y - 14,
      664,
      y + 14,
      14,
      palette.pill,
    );

    if (done) {
      img.fillCircle(
        image,
        x: 326,
        y: y,
        radius: 34,
        color: palette.accent,
        antialias: true,
      );
      _stroke(image, 312, y, 323, y + 12, 12, img.ColorRgb8(255, 255, 255));
      _stroke(image, 323, y + 12, 345, y - 12, 12, img.ColorRgb8(255, 255, 255));
    } else {
      img.fillCircle(
        image,
        x: 326,
        y: y,
        radius: 35,
        color: palette.ink,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 326,
        y: y,
        radius: 28,
        color: palette.card,
        antialias: true,
      );
    }
  }

  img.fillCircle(
    image,
    x: 716,
    y: 716,
    radius: 112,
    color: palette.card,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 716,
    y: 716,
    radius: 104,
    color: palette.accent,
    antialias: true,
  );
  _stroke(image, 672, 714, 708, 750, 26, img.ColorRgb8(255, 255, 255));
  _stroke(image, 708, 750, 766, 678, 26, img.ColorRgb8(255, 255, 255));
}

void _roundedRect(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: x1 + radius,
    y1: y1,
    x2: x2 - radius,
    y2: y2,
    color: color,
  );
  img.fillRect(
    image,
    x1: x1,
    y1: y1 + radius,
    x2: x2,
    y2: y2 - radius,
    color: color,
  );
  for (final List<int> corner in <List<int>>[
    <int>[x1 + radius, y1 + radius],
    <int>[x2 - radius, y1 + radius],
    <int>[x1 + radius, y2 - radius],
    <int>[x2 - radius, y2 - radius],
  ]) {
    img.fillCircle(
      image,
      x: corner[0],
      y: corner[1],
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _stroke(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int width,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: width,
    antialias: true,
  );
  final int radius = width ~/ 2;
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

img.Color _mix(img.Color from, img.Color to, double t) {
  return img.ColorRgba8(
    (from.r + (to.r - from.r) * t).round(),
    (from.g + (to.g - from.g) * t).round(),
    (from.b + (to.b - from.b) * t).round(),
    (from.a + (to.a - from.a) * t).round(),
  );
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
