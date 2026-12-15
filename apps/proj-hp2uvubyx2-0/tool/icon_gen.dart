import 'dart:io';

import 'package:image/image.dart' as img;

/// Draws the Simple Notes launcher icon.
///
/// Usage: dart run tool/icon_gen.dart "Simple Notes" "Modern (Material 3)"
///
/// The mark is a sheet of paper with soft ruled lines and a pencil, drawn in a
/// tonal indigo palette that echoes the in-app Material 3 theme. The geometry
/// is rebuilt from primitives rather than loaded from a font or SVG.
void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Simple Notes';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _paletteFor('$name|$style');

  Directory('assets/icon').createSync(recursive: true);

  final full = _opaqueIcon(palette);
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(full, level: 9));

  final foreground = _foregroundIcon(palette);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));
}

class _Palette {
  _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.accent,
    required this.accentDark,
    required this.paper,
    required this.ink,
    required this.rule,
    required this.eraser,
  });

  final img.Color backgroundTop;
  final img.Color backgroundBottom;
  final img.Color accent;
  final img.Color accentDark;
  final img.Color paper;
  final img.Color ink;
  final img.Color rule;
  final img.Color eraser;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    backgroundTop: img.ColorRgba8(58, 68, 184, 255),
    backgroundBottom: img.ColorRgba8(112, 126, 242, 255),
    accent: img.ColorRgba8(255, 198, 74, 255),
    accentDark: img.ColorRgba8(214, 150, 32, 255),
    paper: img.ColorRgba8(255, 251, 243, 255),
    ink: img.ColorRgba8(42, 46, 92, 255),
    rule: img.ColorRgba8(196, 203, 242, 255),
    eraser: img.ColorRgba8(255, 143, 163, 255),
  ),
  _Palette(
    backgroundTop: img.ColorRgba8(17, 104, 99, 255),
    backgroundBottom: img.ColorRgba8(60, 170, 156, 255),
    accent: img.ColorRgba8(255, 209, 102, 255),
    accentDark: img.ColorRgba8(202, 150, 40, 255),
    paper: img.ColorRgba8(255, 253, 246, 255),
    ink: img.ColorRgba8(20, 59, 58, 255),
    rule: img.ColorRgba8(191, 227, 221, 255),
    eraser: img.ColorRgba8(255, 143, 112, 255),
  ),
  _Palette(
    backgroundTop: img.ColorRgba8(91, 42, 134, 255),
    backgroundBottom: img.ColorRgba8(158, 95, 205, 255),
    accent: img.ColorRgba8(255, 209, 102, 255),
    accentDark: img.ColorRgba8(202, 150, 40, 255),
    paper: img.ColorRgba8(255, 251, 244, 255),
    ink: img.ColorRgba8(51, 27, 74, 255),
    rule: img.ColorRgba8(220, 200, 240, 255),
    eraser: img.ColorRgba8(255, 159, 192, 255),
  ),
];

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

_Palette _paletteFor(String seed) {
  return _palettes[_stableHash(seed) % _palettes.length];
}

img.Image _opaqueIcon(_Palette palette) {
  const size = 1024;
  final image = img.Image(width: size, height: size, numChannels: 4);

  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: size - 1,
      y2: y,
      color: _mix(palette.backgroundTop, palette.backgroundBottom, t),
      alphaBlend: false,
    );
  }

  img.fillCircle(
    image,
    x: 812,
    y: 192,
    radius: 250,
    color: _withAlpha(palette.paper, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 138,
    y: 886,
    radius: 210,
    color: _withAlpha(palette.paper, 18),
    antialias: true,
  );

  _Symbol(palette: palette, scale: 1).paint(image);
  return image;
}

img.Image _foregroundIcon(_Palette palette) {
  const size = 1024;
  final image = img.Image(width: size, height: size, numChannels: 4);
  _Symbol(palette: palette, scale: 0.88).paint(image);
  return image;
}

class _Symbol {
  const _Symbol({required this.palette, required this.scale});

  final _Palette palette;
  final double scale;

  int _x(num value) => (512 + (value - 512) * scale).round();
  int _y(num value) => (512 + (value - 512) * scale).round();
  int _s(num value) => (value * scale).round();

  void paint(img.Image image) {
    final shadow = img.ColorRgba8(28, 24, 70, 64);
    img.fillRect(
      image,
      x1: _x(300),
      y1: _y(262),
      x2: _x(720),
      y2: _y(788),
      radius: _s(62),
      color: shadow,
    );

    img.fillRect(
      image,
      x1: _x(280),
      y1: _y(232),
      x2: _x(712),
      y2: _y(770),
      radius: _s(68),
      color: _withAlpha(palette.backgroundTop, 150),
    );

    img.fillRect(
      image,
      x1: _x(286),
      y1: _y(238),
      x2: _x(706),
      y2: _y(764),
      radius: _s(62),
      color: palette.paper,
    );

    _roundedLine(image, 352, 382, 642, 382, 28, palette.rule);
    _roundedLine(image, 352, 466, 606, 466, 28, palette.rule);
    _roundedLine(image, 352, 550, 570, 550, 28, palette.rule);
    _roundedLine(image, 352, 634, 476, 634, 28, palette.accent);

    _roundedLine(image, 604, 676, 764, 516, 54, palette.accent);
    _roundedLine(image, 622, 646, 742, 526, 10, _withAlpha(palette.paper, 80));

    img.fillCircle(
      image,
      x: _x(604),
      y: _y(676),
      radius: _s(33),
      color: palette.eraser,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: _x(600),
      y: _y(680),
      radius: _s(14),
      color: _withAlpha(palette.accentDark, 110),
      antialias: true,
    );

    img.drawLine(
      image,
      x1: _x(752),
      y1: _y(528),
      x2: _x(804),
      y2: _y(476),
      color: palette.ink,
      thickness: _s(30),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: _x(804),
      y: _y(476),
      radius: _s(11),
      color: palette.ink,
      antialias: true,
    );
  }

  void _roundedLine(
    img.Image image,
    num x1,
    num y1,
    num x2,
    num y2,
    num thickness,
    img.Color color,
  ) {
    final startX = _x(x1);
    final startY = _y(y1);
    final endX = _x(x2);
    final endY = _y(y2);
    final width = _s(thickness);
    final radius = (width / 2).round();

    img.drawLine(
      image,
      x1: startX,
      y1: startY,
      x2: endX,
      y2: endY,
      color: color,
      thickness: width,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: startX,
      y: startY,
      radius: radius,
      color: color,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: endX,
      y: endY,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

img.Color _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

img.Color _withAlpha(img.Color color, int alpha) {
  return img.ColorRgba8(
      color.r.toInt(), color.g.toInt(), color.b.toInt(), alpha);
}
