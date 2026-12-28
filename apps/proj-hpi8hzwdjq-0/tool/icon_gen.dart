import 'dart:io';

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _scale = 2;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display_name> <design_style>',
    );
    exitCode = 64;
    return;
  }

  final displayName = args[0].trim();
  final designStyle = args[1].trim();
  final variant = _stableHash(displayName.isEmpty ? 'Notes' : displayName) % 2;
  final expressive = _isExpressive(designStyle);

  final fullIcon = _renderIcon(variant, expressive, withBackground: true);
  final foreground = _renderIcon(variant, expressive, withBackground: false);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(fullIcon),
  );
  File('${outputDir.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );

  stdout.writeln(
    'Generated notes launcher icon for "$displayName" using "$designStyle".',
  );
}

bool _isExpressive(String style) {
  final lower = style.toLowerCase();
  return lower.contains('modern') ||
      lower.contains('material') ||
      lower.contains('express');
}

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _renderIcon(
  int variant,
  bool expressive, {
  required bool withBackground,
}) {
  final canvas = img.Image(
    width: _outputSize * _scale,
    height: _outputSize * _scale,
    numChannels: 4,
  );
  if (withBackground) {
    _paintBackground(canvas);
    _paintBackgroundDecor(canvas, expressive);
  }
  _paintSymbol(canvas, variant);
  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );
}

img.ColorRgba8 _hex(int value, [int alpha = 255]) {
  return img.ColorRgba8(
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
    alpha,
  );
}

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round();

void _paintBackground(img.Image canvas) {
  final size = canvas.width;
  final topLeft = _hex(0x5B53E8);
  final bottomRight = _hex(0x2B2382);
  final topR = topLeft.r.toInt();
  final topG = topLeft.g.toInt();
  final topB = topLeft.b.toInt();
  final bottomR = bottomRight.r.toInt();
  final bottomG = bottomRight.g.toInt();
  final bottomB = bottomRight.b.toInt();

  for (var y = 0; y < size; y++) {
    final ty = y / (size - 1);
    for (var x = 0; x < size; x++) {
      final t = ((x / (size - 1)) + ty) / 2;
      canvas.setPixelRgba(
        x,
        y,
        _lerpInt(topR, bottomR, t),
        _lerpInt(topG, bottomG, t),
        _lerpInt(topB, bottomB, t),
        255,
      );
    }
  }
}

void _paintBackgroundDecor(img.Image canvas, bool expressive) {
  _circle(canvas, 905, 95, 390, _hex(0x8B84F8, 56));
  _circle(canvas, 70, 980, 430, _hex(0x1B968E, 54));
  _circle(canvas, 118, 150, 86, _hex(0xFFC857, 40));

  _circle(canvas, 140, 345, expressive ? 24 : 18, _hex(0xFFC857, 185));
  _circle(canvas, 888, 700, expressive ? 22 : 16, _hex(0xFFFFFF, 110));
  if (expressive) {
    _circle(canvas, 900, 848, 13, _hex(0x6FE0D6, 200));
    _circle(canvas, 100, 560, 11, _hex(0xFFFFFF, 130));
  }
}

void _paintSymbol(img.Image canvas, int variant) {
  final tabColor = _hex(variant == 0 ? 0x16857D : 0xB23F73);
  final pencilColor = _hex(variant == 0 ? 0xF0604D : 0x16857D);
  final eraserColor = _hex(0xFFD166);
  final backNoteColor = _hex(0xFFC857);
  final backHighlight = _hex(0xFFE4A8);
  final frontNoteColor = _hex(0xFFF8ED);
  final ink = _hex(0x4039A8);
  final softInk = _hex(0xC4BEF2);
  final white = _hex(0xFFFFFF);

  // A colored index tab peeks out from behind the back sheet.
  _roundedRect(canvas, 714, 336, 88, 80, 26, tabColor);

  // Back sheet of the note stack.
  _roundedRect(canvas, 326, 220, 420, 484, 64, backNoteColor);
  _roundLine(canvas, 372, 258, 548, 258, 18, backHighlight);
  _circle(canvas, 678, 258, 13, backHighlight);

  // Front sheet and its soft shadow.
  _roundedRect(canvas, 256, 288, 424, 492, 66, _hex(0x17104F, 92));
  _roundedRect(canvas, 246, 278, 420, 484, 64, frontNoteColor);

  // Text lines.
  _roundLine(canvas, 316, 366, 566, 366, 26, ink);
  _roundLine(canvas, 316, 432, 590, 432, 24, softInk);
  _roundLine(canvas, 316, 496, 530, 496, 24, softInk);

  // A tag pill with a dot and a short line instead of text.
  _roundedRect(canvas, 316, 568, 176, 64, 32, tabColor);
  _circle(canvas, 350, 600, 10, white);
  _roundLine(canvas, 376, 600, 458, 600, 18, white);

  // Pencil shadow, then the expressive coral (or teal) pencil.
  _roundLine(canvas, 539, 705, 740, 504, 76, _hex(0x17104F, 72));
  _line(canvas, 531.3, 694.7, 732, 494, 76, pencilColor);
  _circle(canvas, 732, 494, 38, pencilColor);

  // Sharpened wooden cone and graphite tip.
  _triangle(canvas, (558.2, 721.6), (504.4, 667.8), (462, 764), _hex(0xF2D7A2));
  _triangle(canvas, (485.1, 753.8), (472.2, 740.9), (462, 764), _hex(0x2A2375));

  // Eraser and ferrule band.
  _circle(canvas, 756, 470, 38, eraserColor);
  _roundLine(canvas, 710.8, 461.5, 764.6, 515.2, 14, _hex(0xFFF3DA));
}

void _roundedRect(
  img.Image canvas,
  num x,
  num y,
  num width,
  num height,
  num radius,
  img.Color color,
) {
  final x1 = (x * _scale).round();
  final y1 = (y * _scale).round();
  final x2 = ((x + width) * _scale).round() - 1;
  final y2 = ((y + height) * _scale).round() - 1;
  img.fillRect(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    radius: radius * _scale,
    color: color,
  );
}

void _circle(
  img.Image canvas,
  num x,
  num y,
  num radius,
  img.Color color,
) {
  img.fillCircle(
    canvas,
    x: (x * _scale).round(),
    y: (y * _scale).round(),
    radius: (radius * _scale).round(),
    color: color,
    antialias: true,
  );
}

void _line(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num thickness,
  img.Color color,
) {
  img.drawLine(
    canvas,
    x1: (x1 * _scale).round(),
    y1: (y1 * _scale).round(),
    x2: (x2 * _scale).round(),
    y2: (y2 * _scale).round(),
    thickness: thickness * _scale,
    color: color,
    antialias: true,
  );
}

void _roundLine(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num thickness,
  img.Color color,
) {
  _line(canvas, x1, y1, x2, y2, thickness, color);
  _circle(canvas, x1, y1, thickness / 2, color);
  _circle(canvas, x2, y2, thickness / 2, color);
}

void _triangle(
  img.Image canvas,
  (num, num) a,
  (num, num) b,
  (num, num) c,
  img.Color color,
) {
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(a.$1 * _scale, a.$2 * _scale),
      img.Point(b.$1 * _scale, b.$2 * _scale),
      img.Point(c.$1 * _scale, c.$2 * _scale),
    ],
    color: color,
  );
}
