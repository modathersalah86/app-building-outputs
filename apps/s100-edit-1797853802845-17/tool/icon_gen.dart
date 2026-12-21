// Deterministic launcher icon generator for Stress 17.
//
// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
//
// Draws a rounded habit checklist card with two checked items and one open
// item, echoing the app's Material 3 tonal green palette. Produces an opaque
// 1024x1024 app icon and a transparent 1024x1024 adaptive foreground whose
// symbol sits inside the central safe zone.

import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 17';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _paletteFor(style);

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(icon, color: palette.background);
  img.fillCircle(
    icon,
    x: 512,
    y: 470,
    radius: 430,
    color: palette.halo,
  );
  _drawSymbol(icon, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icon for "$name" using "$style" style.');
}

class _Palette {
  _Palette({
    required this.background,
    required this.halo,
    required this.card,
    required this.accent,
    required this.muted,
  });

  final img.Color background;
  final img.Color halo;
  final img.Color card;
  final img.Color accent;
  final img.Color muted;
}

// Palette is chosen deterministically from the design style so the same
// name/style pair always yields the same icon.
_Palette _paletteFor(String style) {
  final palettes = <_Palette>[
    _Palette(
      background: img.ColorRgba8(0x1E, 0x4D, 0x3A, 0xFF),
      halo: img.ColorRgba8(0x2F, 0x6B, 0x4F, 0xFF),
      card: img.ColorRgba8(0xF4, 0xF1, 0xE8, 0xFF),
      accent: img.ColorRgba8(0x2F, 0x6B, 0x4F, 0xFF),
      muted: img.ColorRgba8(0xA9, 0xC3, 0xB4, 0xFF),
    ),
    _Palette(
      background: img.ColorRgba8(0x12, 0x3B, 0x4A, 0xFF),
      halo: img.ColorRgba8(0x1E, 0x5A, 0x6B, 0xFF),
      card: img.ColorRgba8(0xF1, 0xF6, 0xF4, 0xFF),
      accent: img.ColorRgba8(0x0F, 0x6E, 0x5C, 0xFF),
      muted: img.ColorRgba8(0x9E, 0xC3, 0xBB, 0xFF),
    ),
    _Palette(
      background: img.ColorRgba8(0x24, 0x40, 0x2E, 0xFF),
      halo: img.ColorRgba8(0x37, 0x5E, 0x44, 0xFF),
      card: img.ColorRgba8(0xF5, 0xF2, 0xE6, 0xFF),
      accent: img.ColorRgba8(0x1E, 0x6B, 0x46, 0xFF),
      muted: img.ColorRgba8(0xB4, 0xC9, 0xAF, 0xFF),
    ),
  ];

  var checksum = 0;
  for (final unit in style.codeUnits) {
    checksum = (checksum * 31 + unit) & 0x7FFFFFFF;
  }
  return palettes[checksum % palettes.length];
}

void _drawSymbol(img.Image image, _Palette palette) {
  // Rounded card, kept inside the central 66% safe zone of the canvas.
  _fillRoundRect(image, 232, 200, 792, 824, 84, palette.card);

  const rowCenters = <int>[336, 512, 688];
  const boxLeft = 300;
  const boxSide = 104;
  const boxRight = boxLeft + boxSide;

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    final boxTop = cy - boxSide ~/ 2;
    final boxBottom = cy + boxSide ~/ 2;
    final checked = i < 2;

    if (checked) {
      _fillRoundRect(
        image,
        boxLeft,
        boxTop,
        boxRight,
        boxBottom,
        28,
        palette.accent,
      );
      _drawCheck(
        image,
        boxLeft + boxSide ~/ 2,
        cy,
        54,
        14,
        palette.card,
      );
    } else {
      _fillRoundRect(
        image,
        boxLeft,
        boxTop,
        boxRight,
        boxBottom,
        28,
        palette.accent,
      );
      _fillRoundRect(
        image,
        boxLeft + 16,
        boxTop + 16,
        boxRight - 16,
        boxBottom - 16,
        18,
        palette.card,
      );
    }

    final lineColor = checked ? palette.accent : palette.muted;
    _fillRoundRect(image, 452, cy - 18, 716, cy + 18, 18, lineColor);
  }
}

void _fillRoundRect(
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
  img.fillCircle(image, x: x1 + radius, y: y1 + radius, radius: radius, color: color);
  img.fillCircle(image, x: x2 - radius, y: y1 + radius, radius: radius, color: color);
  img.fillCircle(image, x: x1 + radius, y: y2 - radius, radius: radius, color: color);
  img.fillCircle(image, x: x2 - radius, y: y2 - radius, radius: radius, color: color);
}

void _drawCheck(
  img.Image image,
  int cx,
  int cy,
  int scale,
  int thickness,
  img.Color color,
) {
  final p1x = cx - (scale * 0.42).round();
  final p1y = cy + (scale * 0.02).round();
  final p2x = cx - (scale * 0.10).round();
  final p2y = cy + (scale * 0.34).round();
  final p3x = cx + (scale * 0.46).round();
  final p3y = cy - (scale * 0.34).round();

  _thickLine(image, p1x, p1y, p2x, p2y, thickness, color);
  _thickLine(image, p2x, p2y, p3x, p3y, thickness, color);
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final radius = thickness ~/ 2;
  img.fillCircle(image, x: x1, y: y1, radius: radius, color: color);
  img.fillCircle(image, x: x2, y: y2, radius: radius, color: color);
}
