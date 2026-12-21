import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 13';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final _Palette palette = _paletteFor(displayName, style);

  final img.Image foreground = _drawSymbol(palette);

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(background, color: palette.background);
  img.fillCircle(
    background,
    x: 884,
    y: 152,
    radius: 430,
    color: palette.backgroundTonal,
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 118,
    y: 924,
    radius: 372,
    color: palette.backgroundTonalDeep,
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 862,
    y: 850,
    radius: 110,
    color: img.ColorRgba8(29, 88, 76, 115),
    antialias: true,
  );

  final img.Image appIcon = img.Image.from(background);
  img.compositeImage(appIcon, foreground);

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated icon for $displayName ($style) in ${outputDir.path}',
  );
}

img.Image _drawSymbol(_Palette palette) {
  final img.Image symbol = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(symbol, color: img.ColorRgba8(0, 0, 0, 0));

  const double cx = _size / 2;
  const double cy = _size / 2;
  const double ringRadius = 252;
  const double stroke = 58;

  _drawArc(
    symbol,
    cx: cx,
    cy: cy,
    radius: ringRadius,
    thickness: stroke,
    startAngle: -math.pi / 2,
    sweepAngle: math.pi * 2,
    color: palette.cream,
  );

  _drawArc(
    symbol,
    cx: cx,
    cy: cy,
    radius: ringRadius,
    thickness: stroke,
    startAngle: -math.pi / 2,
    sweepAngle: math.pi * 0.72,
    color: palette.accent,
  );

  final img.ColorRgba8 checkColor = palette.cream;
  _drawRoundLine(
    symbol,
    x1: (cx - 102).round(),
    y1: (cy + 6).round(),
    x2: (cx - 28).round(),
    y2: (cy + 78).round(),
    thickness: 54,
    color: checkColor,
  );
  _drawRoundLine(
    symbol,
    x1: (cx - 28).round(),
    y1: (cy + 78).round(),
    x2: (cx + 116).round(),
    y2: (cy - 76).round(),
    thickness: 54,
    color: checkColor,
  );

  return symbol;
}

void _drawArc(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required double startAngle,
  required double sweepAngle,
  required img.Color color,
}) {
  final double arcLength = radius * sweepAngle.abs();
  final int steps = math.max(24, (arcLength / (thickness * 0.22)).ceil());
  final int brushRadius = (thickness / 2).round();

  for (int i = 0; i <= steps; i++) {
    final double angle = startAngle + sweepAngle * (i / steps);
    final int x = (cx + radius * math.cos(angle)).round();
    final int y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: brushRadius,
      color: color,
      antialias: true,
    );
  }
}

void _drawRoundLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double distance = math.sqrt(dx * dx + dy * dy);
  final int radius = (thickness / 2).round();
  final int steps = math.max(2, (distance / (radius * 0.28)).ceil());

  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

_Palette _paletteFor(String displayName, String style) {
  final List<img.ColorRgba8> accents = <img.ColorRgba8>[
    img.ColorRgba8(246, 181, 92, 255),
    img.ColorRgba8(242, 139, 118, 255),
    img.ColorRgba8(143, 207, 255, 255),
  ];

  int seed = 0;
  for (final int unit in '$displayName|$style'.codeUnits) {
    seed = (seed * 31 + unit) & 0x7fffffff;
  }

  return _Palette(
    background: img.ColorRgba8(18, 63, 55, 255),
    backgroundTonal: img.ColorRgba8(29, 88, 76, 255),
    backgroundTonalDeep: img.ColorRgba8(22, 72, 63, 255),
    cream: img.ColorRgba8(248, 243, 233, 255),
    accent: accents[seed % accents.length],
  );
}

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundTonal,
    required this.backgroundTonalDeep,
    required this.cream,
    required this.accent,
  });

  final img.ColorRgba8 background;
  final img.ColorRgba8 backgroundTonal;
  final img.ColorRgba8 backgroundTonalDeep;
  final img.ColorRgba8 cream;
  final img.ColorRgba8 accent;
}
