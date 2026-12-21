import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

// Reference geometry: Material Symbols "checklist" merged with a rounded
// task card, redrawn with simple primitives in a calm tonal palette.
void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 24';
  final String style = args.length > 1 ? args[1] : 'modern';

  final img.Color accent = _accentFor(name, style);

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 3,
  );
  _drawBackground(background);
  _drawSymbol(background, accent: accent, withShadow: true);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, accent: accent, withShadow: false);

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated Stress 24 launcher icon for "$name" ($style).');
}

img.Color _accentFor(String name, String style) {
  final int hash = _stableHash('$name|$style');
  const List<List<int>> accents = <List<int>>[
    <int>[0xA8, 0xD8, 0xB9],
    <int>[0xF0, 0xC3, 0x6B],
    <int>[0xF0, 0x9A, 0x7A],
  ];
  final List<int> rgb = accents[hash % accents.length];
  return img.ColorRgba8(rgb[0], rgb[1], rgb[2], 0xFF);
}

int _stableHash(String input) {
  int hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

void _drawBackground(img.Image canvas) {
  final img.Color deep = img.ColorRgba8(0x1D, 0x46, 0x3B, 0xFF);
  final img.Color primary = img.ColorRgba8(0x2F, 0x6D, 0x5A, 0xFF);
  final img.Color mid = img.ColorRgba8(0x35, 0x75, 0x61, 0xFF);
  final img.Color light = img.ColorRgba8(0x3C, 0x7D, 0x68, 0xFF);

  img.fill(canvas, color: deep);
  img.fillCircle(canvas, x: 512, y: 470, radius: 460, color: primary);
  img.fillCircle(canvas, x: 806, y: 806, radius: 240, color: mid);
  img.fillCircle(canvas, x: 190, y: 200, radius: 180, color: light);
  img.fillCircle(canvas, x: 870, y: 170, radius: 110, color: light);
}

void _drawSymbol(
  img.Image canvas, {
  required img.Color accent,
  required bool withShadow,
}) {
  final img.Color cream = img.ColorRgba8(0xF7, 0xF2, 0xE8, 0xFF);
  final img.Color deep = img.ColorRgba8(0x1D, 0x46, 0x3B, 0xFF);
  final img.Color primary = img.ColorRgba8(0x2F, 0x6D, 0x5A, 0xFF);
  final img.Color ink = img.ColorRgba8(0x44, 0x55, 0x4D, 0xFF);
  final img.Color muted = img.ColorRgba8(0xBC, 0xC8, 0xC0, 0xFF);
  final img.Color track = img.ColorRgba8(0xD5, 0xDE, 0xD6, 0xFF);

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: 276,
      y1: 278,
      x2: 780,
      y2: 790,
      radius: 92,
      color: img.ColorRgba8(0x0B, 0x22, 0x1C, 0x66),
    );
  }

  // Rounded checklist card.
  img.fillRect(
    canvas,
    x1: 262,
    y1: 252,
    x2: 762,
    y2: 772,
    radius: 88,
    color: cream,
  );

  const List<int> rows = <int>[362, 512, 662];
  const int circleX = 372;
  const int radius = 36;

  for (int i = 0; i < rows.length; i++) {
    final int y = rows[i];
    if (i == 0) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: y,
        radius: radius,
        color: primary,
        antialias: true,
      );
      _drawCheck(canvas, circleX, y, cream);
      _roundLine(canvas, 440, y, 678, y, 26, ink);
    } else if (i == 1) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: y,
        radius: radius,
        color: accent,
        antialias: true,
      );
      _drawCheck(canvas, circleX, y, deep);
      _roundLine(canvas, 440, y, 678, y, 26, ink);
    } else {
      img.fillCircle(
        canvas,
        x: circleX,
        y: y,
        radius: radius,
        color: track,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: circleX,
        y: y,
        radius: 25,
        color: cream,
        antialias: true,
      );
      _roundLine(canvas, 440, y, 612, y, 26, muted);
    }
  }

  // Accent sparkle badge tucked into the card corner.
  const int badgeX = 720;
  const int badgeY = 300;
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 66,
    color: deep,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 57,
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 11,
    color: deep,
    antialias: true,
  );
  _roundLine(canvas, badgeX, badgeY - 34, badgeX, badgeY - 18, 9, deep);
  _roundLine(canvas, badgeX, badgeY + 18, badgeX, badgeY + 34, 9, deep);
  _roundLine(canvas, badgeX - 34, badgeY, badgeX - 18, badgeY, 9, deep);
  _roundLine(canvas, badgeX + 18, badgeY, badgeX + 34, badgeY, 9, deep);
}

void _drawCheck(img.Image canvas, int cx, int cy, img.Color color) {
  _roundLine(canvas, cx - 16, cy + 1, cx - 5, cy + 12, 11, color);
  _roundLine(canvas, cx - 5, cy + 12, cx + 18, cy - 12, 11, color);
}

void _roundLine(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int cap = thickness ~/ 2;
  img.fillCircle(canvas,
      x: x1, y: y1, radius: cap, color: color, antialias: true);
  img.fillCircle(canvas,
      x: x2, y: y2, radius: cap, color: color, antialias: true);
}
