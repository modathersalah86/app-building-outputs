import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.accent,
    required this.card,
    required this.ink,
    required this.soft,
    required this.ring,
  });

  final int bgTop;
  final int bgBottom;
  final int glow;
  final int accent;
  final int card;
  final int ink;
  final int soft;
  final int ring;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0x2E5D44,
    bgBottom: 0x163A29,
    glow: 0x9BE28B,
    accent: 0xC9F2A6,
    card: 0xF6FBF3,
    ink: 0x2F6B46,
    soft: 0xC3D8C6,
    ring: 0x8FB49A,
  ),
  _Palette(
    bgTop: 0x1F4E4C,
    bgBottom: 0x0F2D2D,
    glow: 0x8FE3D3,
    accent: 0xA8EFE2,
    card: 0xF1FBF9,
    ink: 0x1F6B62,
    soft: 0xBFDAD6,
    ring: 0x83B3AC,
  ),
  _Palette(
    bgTop: 0x45572A,
    bgBottom: 0x253116,
    glow: 0xD7EC8A,
    accent: 0xE4F5A8,
    card: 0xFAFBEF,
    ink: 0x4C6A2C,
    soft: 0xCFDAB8,
    ring: 0x9BAE7C,
  ),
];

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _palettes[_hash('$displayName|$style') % _palettes.length];

  final background = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(background, palette);
  _paintSymbol(background, palette, withShadow: true);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _color(0x000000, 0));
  _paintSymbol(foreground, palette, withShadow: false);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 9));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln(
    'Wrote launcher icons for $displayName ($style) using the '
    '${_palettes.indexOf(palette) + 1} of ${_palettes.length} palettes.',
  );
}

int _hash(String input) {
  var hash = 0;
  for (final unit in input.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _color(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xff,
      (hex >> 8) & 0xff,
      hex & 0xff,
      alpha,
    );

void _paintBackground(img.Image image, _Palette palette) {
  final top = _color(palette.bgTop);
  final bottom = _color(palette.bgBottom);
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = img.ColorRgba8(
      (top.r + (bottom.r - top.r) * t).round(),
      (top.g + (bottom.g - top.g) * t).round(),
      (top.b + (bottom.b - top.b) * t).round(),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    image,
    x: 176,
    y: 168,
    radius: 420,
    color: _color(palette.glow, 46),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 912,
    y: 936,
    radius: 380,
    color: _color(palette.glow, 28),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 850,
    y: 182,
    radius: 22,
    color: _color(palette.accent),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 148,
    y: 862,
    radius: 15,
    color: _color(palette.accent, 190),
    antialias: true,
  );
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required bool withShadow,
}) {
  if (withShadow) {
    img.fillRect(
      image,
      x1: 248,
      y1: 240,
      x2: 824,
      y2: 816,
      radius: 156,
      color: _color(0x000000, 64),
    );
  }

  img.fillRect(
    image,
    x1: 224,
    y1: 212,
    x2: 800,
    y2: 788,
    radius: 152,
    color: _color(palette.accent),
  );
  img.fillRect(
    image,
    x1: 242,
    y1: 230,
    x2: 782,
    y2: 770,
    radius: 136,
    color: _color(palette.card),
  );

  const rows = <int>[354, 500, 646];
  for (var index = 0; index < rows.length; index++) {
    final centerY = rows[index];
    final done = index < 2;
    const centerX = 352;
    const radius = 42;

    if (done) {
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: radius,
        color: _color(palette.ink),
        antialias: true,
      );
      _checkMark(image, centerX, centerY, _color(0xFFFFFF));
      img.fillRect(
        image,
        x1: 430,
        y1: centerY - 16,
        x2: 680,
        y2: centerY + 16,
        radius: 16,
        color: _color(palette.ink),
      );
    } else {
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: radius,
        color: _color(palette.ring),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: radius - 10,
        color: _color(palette.card),
        antialias: true,
      );
      img.fillRect(
        image,
        x1: 430,
        y1: centerY - 16,
        x2: 680,
        y2: centerY + 16,
        radius: 16,
        color: _color(palette.soft),
      );
    }
  }
}

void _checkMark(img.Image image, int centerX, int centerY, img.Color color) {
  img.drawLine(
    image,
    x1: centerX - 18,
    y1: centerY,
    x2: centerX - 4,
    y2: centerY + 14,
    color: color,
    thickness: 12,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: centerX - 4,
    y1: centerY + 14,
    x2: centerX + 22,
    y2: centerY - 16,
    color: color,
    thickness: 12,
    antialias: true,
  );
}
