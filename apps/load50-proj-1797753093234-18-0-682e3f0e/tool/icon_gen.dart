import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  _Palette({
    required int background,
    required int halo,
    required int halo2,
    required int shadow,
    required int card,
    required int track,
    required int accent,
    required int ink,
  })  : background = _rgb(background),
        halo = _rgb(halo),
        halo2 = _rgb(halo2),
        shadow = _rgb(shadow),
        card = _rgb(card),
        track = _rgb(track),
        accent = _rgb(accent),
        ink = _rgb(ink);

  final img.Color background;
  final img.Color halo;
  final img.Color halo2;
  final img.Color shadow;
  final img.Color card;
  final img.Color track;
  final img.Color accent;
  final img.Color ink;
}

img.ColorRgb8 _rgb(int hex) => img.ColorRgb8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
    );

final List<_Palette> _palettes = <_Palette>[
  // Indigo with mint accent, a calm "done" tone for a daily checklist.
  _Palette(
    background: 0x0E1738,
    halo: 0x17265A,
    halo2: 0x1D2F6B,
    shadow: 0x081029,
    card: 0xF5F7FF,
    track: 0xD5DCF7,
    accent: 0x39D69B,
    ink: 0x25378C,
  ),
  // Deep teal with warm amber accent.
  _Palette(
    background: 0x0B2426,
    halo: 0x123538,
    halo2: 0x164247,
    shadow: 0x061718,
    card: 0xF3FBF8,
    track: 0xCFE9E2,
    accent: 0xE08A1E,
    ink: 0x0D5C55,
  ),
  // Plum with coral accent.
  _Palette(
    background: 0x221436,
    halo: 0x2E1C4A,
    halo2: 0x3A245C,
    shadow: 0x140A22,
    card: 0xFAF5FF,
    track: 0xE4D5F7,
    accent: 0xE5534B,
    ink: 0x5B1E66,
  ),
];

int _seedFor(String name, String style) {
  var hash = 17;
  for (final int unit in '$name::$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

_Palette _pickPalette(String name, String style) {
  final String lowerStyle = style.toLowerCase();
  if (lowerStyle.contains('mono')) {
    return _palettes.first;
  }
  final int index = _seedFor(name, style) % _palettes.length;
  return _palettes[index];
}

/// Draws a rounded checklist card with a progress ring and a bold check mark.
void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required bool opaqueBackground,
}) {
  if (opaqueBackground) {
    img.fill(image, color: palette.background);
    img.fillCircle(
      image,
      x: 512,
      y: 512,
      radius: 440,
      color: palette.halo,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 704,
      y: 320,
      radius: 230,
      color: palette.halo2,
      antialias: true,
    );
    img.fillRect(
      image,
      x1: 276,
      y1: 258,
      x2: 780,
      y2: 812,
      radius: 136,
      color: palette.shadow,
    );
  }

  // Rounded card that carries the checklist symbol.
  img.fillRect(
    image,
    x1: 262,
    y1: 236,
    x2: 762,
    y2: 788,
    radius: 132,
    color: palette.card,
  );

  const int cx = 512;
  const int cy = 512;
  const int outerRadius = 171;
  const int innerRadius = 135;
  const int trackRadius = 153;

  // Progress ring track.
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: outerRadius,
    color: palette.track,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: innerRadius,
    color: palette.card,
    antialias: true,
  );

  // Progress arc: about 72 percent of the ring, starting at the top.
  const double start = -math.pi / 2;
  const double sweep = 1.44 * math.pi;
  const int steps = 240;
  for (int i = 0; i <= steps; i += 1) {
    final double angle = start + sweep * (i / steps);
    final int x = (cx + trackRadius * math.cos(angle)).round();
    final int y = (cy + trackRadius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: 18,
      color: palette.accent,
      antialias: true,
    );
  }

  // Bold check mark inside the ring.
  const List<List<int>> points = <List<int>>[
    <int>[440, 520],
    <int>[492, 572],
    <int>[594, 456],
  ];
  for (int i = 0; i < points.length - 1; i += 1) {
    img.drawLine(
      image,
      x1: points[i][0],
      y1: points[i][1],
      x2: points[i + 1][0],
      y2: points[i + 1][1],
      color: palette.ink,
      thickness: 42,
      antialias: true,
    );
  }
  for (final List<int> point in points) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: 21,
      color: palette.ink,
      antialias: true,
    );
  }
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 18-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _pickPalette(name, style);

  final img.Image opaque = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintSymbol(opaque, palette, opaqueBackground: true);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintSymbol(foreground, palette, opaqueBackground: false);

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final File iconFile = File('assets/icon/app_icon.png');
  iconFile.writeAsBytesSync(img.encodePng(opaque));

  final File foregroundFile = File('assets/icon/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated ${iconFile.path} for "$name" ($style).');
  stdout.writeln('Generated ${foregroundFile.path}.');
}
