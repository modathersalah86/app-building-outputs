import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 93';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final img.Image icon = _render(palette, foreground: false);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground = _render(palette, foreground: true);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in assets/icon/.',
  );
}

class _Palette {
  _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.card,
    required this.primary,
    required this.primaryDeep,
    required this.track,
    required this.outline,
    required this.accent,
    required this.accentInk,
  });

  final img.ColorRgba8 bgTop;
  final img.ColorRgba8 bgBottom;
  final img.ColorRgba8 glow;
  final img.ColorRgba8 card;
  final img.ColorRgba8 primary;
  final img.ColorRgba8 primaryDeep;
  final img.ColorRgba8 track;
  final img.ColorRgba8 outline;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 accentInk;
}

_Palette _paletteFor(String name, String style) {
  final String key = '${style.toLowerCase()} ${name.toLowerCase()}';
  final int seed = name.runes.fold<int>(7, (int acc, int rune) => (acc * 31 + rune) & 0x7fffffff);
  final int variant = (seed + style.length) % 3;

  final List<_Palette> options = <_Palette>[
    _Palette(
      bgTop: img.ColorRgba8(18, 58, 52, 255),
      bgBottom: img.ColorRgba8(31, 92, 80, 255),
      glow: img.ColorRgba8(120, 205, 175, 255),
      card: img.ColorRgba8(244, 251, 247, 255),
      primary: img.ColorRgba8(47, 111, 94, 255),
      primaryDeep: img.ColorRgba8(28, 82, 68, 255),
      track: img.ColorRgba8(198, 219, 211, 255),
      outline: img.ColorRgba8(160, 190, 179, 255),
      accent: img.ColorRgba8(232, 176, 75, 255),
      accentInk: img.ColorRgba8(70, 44, 6, 255),
    ),
    _Palette(
      bgTop: img.ColorRgba8(26, 50, 84, 255),
      bgBottom: img.ColorRgba8(43, 82, 120, 255),
      glow: img.ColorRgba8(150, 200, 240, 255),
      card: img.ColorRgba8(246, 250, 253, 255),
      primary: img.ColorRgba8(61, 107, 158, 255),
      primaryDeep: img.ColorRgba8(38, 76, 120, 255),
      track: img.ColorRgba8(201, 216, 232, 255),
      outline: img.ColorRgba8(160, 183, 208, 255),
      accent: img.ColorRgba8(240, 150, 96, 255),
      accentInk: img.ColorRgba8(84, 38, 10, 255),
    ),
    _Palette(
      bgTop: img.ColorRgba8(52, 42, 84, 255),
      bgBottom: img.ColorRgba8(90, 66, 128, 255),
      glow: img.ColorRgba8(205, 180, 245, 255),
      card: img.ColorRgba8(250, 247, 253, 255),
      primary: img.ColorRgba8(112, 82, 164, 255),
      primaryDeep: img.ColorRgba8(78, 54, 124, 255),
      track: img.ColorRgba8(220, 210, 234, 255),
      outline: img.ColorRgba8(180, 166, 204, 255),
      accent: img.ColorRgba8(126, 205, 166, 255),
      accentInk: img.ColorRgba8(18, 66, 46, 255),
    ),
  ];

  if (key.contains('dark')) {
    return options[0];
  }
  return options[variant];
}

img.Image _render(_Palette p, {required bool foreground}) {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  if (foreground) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    _paintBackground(image, p);
  }

  _paintChecklist(image, p, foreground: foreground);
  return image;
}

void _paintBackground(img.Image image, _Palette p) {
  for (int y = 0; y < _canvas; y += 1) {
    final double t = y / (_canvas - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvas - 1,
      y2: y,
      color: _lerp(p.bgTop, p.bgBottom, t),
    );
  }

  img.fillCircle(
    image,
    x: 880,
    y: 110,
    radius: 330,
    color: _withAlpha(p.glow, 34),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 90,
    y: 950,
    radius: 300,
    color: _withAlpha(p.glow, 26),
    antialias: true,
  );
  _ring(
    image,
    x: 920,
    y: 930,
    radius: 190,
    thickness: 26,
    color: _withAlpha(p.accent, 60),
  );
  _ring(
    image,
    x: 70,
    y: 120,
    radius: 120,
    thickness: 18,
    color: _withAlpha(p.glow, 70),
  );
  img.fillCircle(
    image,
    x: 150,
    y: 190,
    radius: 20,
    color: _withAlpha(p.accent, 200),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 905,
    y: 720,
    radius: 14,
    color: _withAlpha(p.glow, 180),
    antialias: true,
  );
}

void _paintChecklist(img.Image image, _Palette p, {required bool foreground}) {
  final double s = foreground ? 0.82 : 1.0;
  int tx(double x) => (512 + (x - 512) * s).round();
  int ty(double y) => (512 + (y - 512) * s).round();
  int ts(double v) => (v * s).round();

  final int cardX1 = tx(292);
  final int cardY1 = ty(222);
  final int cardX2 = tx(732);
  final int cardY2 = ty(762);
  final int cardRadius = ts(68);

  if (!foreground) {
    img.fillRect(
      image,
      x1: cardX1 - ts(6),
      y1: cardY1 + ts(18),
      x2: cardX2 + ts(6),
      y2: cardY2 + ts(26),
      radius: cardRadius + ts(6),
      color: img.ColorRgba8(6, 22, 18, 70),
    );
  }

  img.fillRect(
    image,
    x1: cardX1,
    y1: cardY1,
    x2: cardX2,
    y2: cardY2,
    radius: cardRadius,
    color: p.card,
  );

  final int clipX1 = tx(430);
  final int clipY1 = ty(176);
  final int clipX2 = tx(594);
  final int clipY2 = ty(254);
  img.fillRect(
    image,
    x1: clipX1,
    y1: clipY1,
    x2: clipX2,
    y2: clipY2,
    radius: ts(32),
    color: p.primaryDeep,
  );
  img.fillCircle(
    image,
    x: tx(512),
    y: ty(206),
    radius: ts(13),
    color: p.card,
    antialias: true,
  );

  final List<int> rowCenters = <int>[ty(372), ty(492), ty(612)];
  final List<bool> done = <bool>[true, true, false];

  for (int row = 0; row < rowCenters.length; row += 1) {
    final int cy = rowCenters[row];
    final int cx = tx(388);
    final int circleRadius = ts(36);

    if (done[row]) {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: circleRadius,
        color: p.primary,
        antialias: true,
      );
      _check(
        image,
        cx: cx,
        cy: cy,
        radius: circleRadius * 0.62,
        color: p.card,
        thickness: ts(10),
      );
    } else {
      _ring(
        image,
        x: cx,
        y: cy,
        radius: circleRadius - ts(4),
        thickness: ts(8),
        color: p.outline,
      );
    }

    final int lineStart = tx(456);
    final int lineEnd = done[row] ? tx(660) : tx(604);
    final int lineHeight = ts(26);
    img.fillRect(
      image,
      x1: lineStart,
      y1: cy - lineHeight ~/ 2,
      x2: lineEnd,
      y2: cy + lineHeight ~/ 2,
      radius: lineHeight ~/ 2,
      color: done[row] ? p.track : _lerp(p.track, p.card, 0.45),
    );
  }

  final int badgeX = tx(712);
  final int badgeY = ty(714);
  final int badgeRadius = ts(104);

  if (!foreground) {
    img.fillCircle(
      image,
      x: badgeX,
      y: badgeY + ts(12),
      radius: badgeRadius + ts(4),
      color: img.ColorRgba8(6, 22, 18, 70),
      antialias: true,
    );
  }

  img.fillCircle(
    image,
    x: badgeX,
    y: badgeY,
    radius: badgeRadius,
    color: p.accent,
    antialias: true,
  );
  _ring(
    image,
    x: badgeX,
    y: badgeY,
    radius: badgeRadius - ts(14),
    thickness: ts(5),
    color: _withAlpha(p.card, 110),
  );
  _check(
    image,
    cx: badgeX,
    cy: badgeY,
    radius: badgeRadius * 0.52,
    color: p.accentInk,
    thickness: ts(22),
  );
}

void _check(
  img.Image image, {
  required int cx,
  required int cy,
  required double radius,
  required img.Color color,
  required int thickness,
}) {
  final int ax = (cx - radius * 0.82).round();
  final int ay = (cy + radius * 0.02).round();
  final int bx = (cx - radius * 0.22).round();
  final int by = (cy + radius * 0.58).round();
  final int dx = (cx + radius * 0.86).round();
  final int dy = (cy - radius * 0.56).round();

  img.drawLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: bx,
    y1: by,
    x2: dx,
    y2: dy,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final int cap = thickness ~/ 2;
  for (final List<int> point in <List<int>>[
    <int>[ax, ay],
    <int>[bx, by],
    <int>[dx, dy],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

void _ring(
  img.Image image, {
  required int x,
  required int y,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  final double outer = radius + thickness / 2.0;
  final double inner = radius - thickness / 2.0;
  final int minX = math.max(0, (x - outer - 1).floor());
  final int maxX = math.min(image.width - 1, (x + outer + 1).ceil());
  final int minY = math.max(0, (y - outer - 1).floor());
  final int maxY = math.min(image.height - 1, (y + outer + 1).ceil());
  final double baseAlpha = color.a / 255.0;

  for (int py = minY; py <= maxY; py += 1) {
    for (int px = minX; px <= maxX; px += 1) {
      final double dx = (px - x).toDouble();
      final double dy = (py - y).toDouble();
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double outerCoverage = (outer - distance + 0.5).clamp(0.0, 1.0);
      final double innerCoverage = (distance - inner + 0.5).clamp(0.0, 1.0);
      final double coverage = outerCoverage * innerCoverage;
      if (coverage > 0) {
        img.drawPixel(
          image,
          px,
          py,
          color,
          alpha: baseAlpha * coverage,
        );
      }
    }
  }
}

img.ColorRgba8 _lerp(img.ColorRgba8 a, img.ColorRgba8 b, double t) {
  int mix(num from, num to) => (from + (to - from) * t).round().clamp(0, 255);
  return img.ColorRgba8(
    mix(a.r, b.r),
    mix(a.g, b.g),
    mix(a.b, b.b),
    mix(a.a, b.a),
  );
}

img.ColorRgba8 _withAlpha(img.ColorRgba8 color, int alpha) =>
    img.ColorRgba8(color.r.toInt(), color.g.toInt(), color.b.toInt(), alpha);
