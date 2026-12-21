import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 88';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final img.Image icon = img.Image(width: _size, height: _size);
  _paintBackground(icon, palette);
  _paintSymbol(icon, palette);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground, palette);

  final Directory directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote app icon for "$name" with style "$style".');
}

void _paintBackground(img.Image image, _Palette palette) {
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgb(
        _lerp(palette.bgTop[0], palette.bgBottom[0], t),
        _lerp(palette.bgTop[1], palette.bgBottom[1], t),
        _lerp(palette.bgTop[2], palette.bgBottom[2], t),
      ),
    );
  }

  img.fillCircle(
    image,
    x: (_size * 0.82).round(),
    y: (_size * 0.16).round(),
    radius: (_size * 0.34).round(),
    color: _rgb(palette.glow[0], palette.glow[1], palette.glow[2]),
  );
  img.fillCircle(
    image,
    x: (_size * 0.12).round(),
    y: (_size * 0.9).round(),
    radius: (_size * 0.28).round(),
    color: _rgb(palette.glow[0], palette.glow[1], palette.glow[2]),
  );
}

void _paintSymbol(img.Image image, _Palette palette) {
  final int left = (_size * 0.26).round();
  final int top = (_size * 0.26).round();
  final int right = (_size * 0.74).round();
  final int bottom = (_size * 0.74).round();
  final int corner = (_size * 0.1).round();

  final img.Color card = img.ColorRgba8(255, 255, 255, 255);
  _roundedRect(image, left, top, right, bottom, corner, card);

  final int checkX = (_size * 0.39).round();
  final int lineStart = (_size * 0.48).round();
  final int lineEnd = (_size * 0.66).round();
  final int checkRadius = (_size * 0.047).round();
  final int lineThickness = (_size * 0.034).round();

  final List<double> rows = <double>[0.39, 0.52, 0.65];
  for (int i = 0; i < rows.length; i++) {
    final int y = (_size * rows[i]).round();

    if (i == 0) {
      img.fillCircle(
        image,
        x: checkX,
        y: y,
        radius: checkRadius,
        color: _rgb(palette.accent[0], palette.accent[1], palette.accent[2]),
      );
      final int tick = (_size * 0.018).round();
      final img.Color white = img.ColorRgba8(255, 255, 255, 255);
      img.drawLine(
        image,
        x1: checkX - (checkRadius * 0.55).round(),
        y1: y + (checkRadius * 0.05).round(),
        x2: checkX - (checkRadius * 0.12).round(),
        y2: y + (checkRadius * 0.45).round(),
        color: white,
        thickness: tick,
      );
      img.drawLine(
        image,
        x1: checkX - (checkRadius * 0.12).round(),
        y1: y + (checkRadius * 0.45).round(),
        x2: checkX + (checkRadius * 0.55).round(),
        y2: y - (checkRadius * 0.45).round(),
        color: white,
        thickness: tick,
      );
    } else {
      img.fillCircle(
        image,
        x: checkX,
        y: y,
        radius: checkRadius,
        color: _rgb(palette.muted[0], palette.muted[1], palette.muted[2]),
      );
      img.fillCircle(
        image,
        x: checkX,
        y: y,
        radius: checkRadius - (_size * 0.018).round(),
        color: card,
      );
    }

    final List<int> lineColor = i == 0 ? palette.accentDark : palette.muted;
    _roundedBar(
      image,
      lineStart,
      y,
      lineEnd,
      y,
      lineThickness,
      _rgb(lineColor[0], lineColor[1], lineColor[2]),
    );
  }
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
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y1 + radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y1 + radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y2 - radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y2 - radius,
    radius: radius,
    color: color,
  );
}

void _roundedBar(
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
  );
  final int cap = thickness ~/ 2;
  img.fillCircle(image, x: x1, y: y1, radius: cap, color: color);
  img.fillCircle(image, x: x2, y: y2, radius: cap, color: color);
}

img.Color _rgb(int r, int g, int b) => img.ColorRgba8(r, g, b, 255);

int _lerp(int from, int to, double t) {
  return (from + (to - from) * t).round().clamp(0, 255);
}

int _hash(String value) {
  int hash = 0;
  for (final int unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.accent,
    required this.accentDark,
    required this.muted,
  });

  final List<int> bgTop;
  final List<int> bgBottom;
  final List<int> glow;
  final List<int> accent;
  final List<int> accentDark;
  final List<int> muted;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: <int>[0, 121, 107],
    bgBottom: <int>[0, 77, 78],
    glow: <int>[0, 137, 123],
    accent: <int>[255, 183, 77],
    accentDark: <int>[255, 160, 0],
    muted: <int>[176, 190, 197],
  ),
  _Palette(
    bgTop: <int>[49, 46, 129],
    bgBottom: <int>[30, 27, 75],
    glow: <int>[67, 56, 202],
    accent: <int>[125, 211, 252],
    accentDark: <int>[56, 189, 248],
    muted: <int>[199, 210, 254],
  ),
  _Palette(
    bgTop: <int>[136, 19, 55],
    bgBottom: <int>[76, 5, 25],
    glow: <int>[190, 24, 93],
    accent: <int>[253, 230, 138],
    accentDark: <int>[251, 191, 36],
    muted: <int>[251, 207, 232],
  ),
  _Palette(
    bgTop: <int>[22, 101, 52],
    bgBottom: <int>[20, 83, 45],
    glow: <int>[28, 140, 72],
    accent: <int>[254, 240, 138],
    accentDark: <int>[250, 204, 21],
    muted: <int>[187, 247, 208],
  ),
];
