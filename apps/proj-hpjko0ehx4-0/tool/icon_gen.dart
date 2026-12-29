import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display-name> <style>',
    );
    exit(64);
  }

  final String displayName = args[0];
  final String style = args[1];
  final int seed = '$displayName|$style'.codeUnits.fold<int>(
        17,
        (value, unit) => (value * 31 + unit) & 0x7fffffff,
      );

  final img.Image foreground = _drawForeground(seed);
  final img.Image background = _drawBackground(seed);
  img.compositeImage(background, foreground, dstX: 0, dstY: 0);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 6));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated 1024x1024 launcher icons for $displayName ($style) in ${output.path}',
  );
}

img.Image _drawBackground(int seed) {
  final img.Image image = img.Image(width: _canvas, height: _canvas);
  const int startR = 68;
  const int startG = 51;
  const int startB = 200;
  const int endR = 122;
  const int endG = 59;
  const int endB = 219;

  for (int y = 0; y < _canvas; y++) {
    for (int x = 0; x < _canvas; x++) {
      final double t = (x + y) / (2 * (_canvas - 1));
      final double eased = t * t * (3 - 2 * t);
      image.setPixelRgb(
        x,
        y,
        (startR + (endR - startR) * eased).round(),
        (startG + (endG - startG) * eased).round(),
        (startB + (endB - startB) * eased).round(),
      );
    }
  }

  final int glowX = 492 + seed % 48;
  final int glowY = 510 + (seed ~/ 11) % 44;
  img.fillCircle(
    image,
    x: glowX,
    y: glowY,
    radius: 390,
    color: img.ColorRgba8(255, 255, 255, 20),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: glowX - 40,
    y: glowY - 20,
    radius: 250,
    color: img.ColorRgba8(255, 255, 255, 14),
    antialias: true,
  );

  final int ringShift = seed % 13;
  for (final int radius in <int>[418 + ringShift, 430 + ringShift]) {
    img.drawCircle(
      image,
      x: 512,
      y: 512,
      radius: radius,
      color: img.ColorRgba8(255, 255, 255, 18),
      antialias: true,
    );
  }
  for (final int radius in <int>[488 + ringShift, 500 + ringShift]) {
    img.drawCircle(
      image,
      x: 512,
      y: 512,
      radius: radius,
      color: img.ColorRgba8(255, 255, 255, 9),
      antialias: true,
    );
  }

  final int accentX = 140 + seed % 70;
  img.fillCircle(
    image,
    x: accentX,
    y: 132,
    radius: 74,
    color: img.ColorRgba8(255, 200, 87, 20),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _canvas - accentX,
    y: _canvas - 128,
    radius: 104,
    color: img.ColorRgba8(255, 107, 129, 18),
    antialias: true,
  );

  return image;
}

img.Image _drawForeground(int seed) {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  _drawCrescent(
    image,
    outerX: 700,
    outerY: 316,
    outerRadius: 94,
    cutX: 731,
    cutY: 281,
    cutRadius: 86,
  );

  _drawSparkle(
    image,
    cx: 302 + (seed % 9) - 4,
    cy: 304,
    outer: 37,
    inner: 8,
    color: img.ColorRgba8(255, 231, 168, 255),
  );
  _drawSparkle(
    image,
    cx: 374,
    cy: 236 + (seed % 7) - 3,
    outer: 19,
    inner: 4.3,
    color: img.ColorRgba8(255, 255, 255, 235),
  );

  final img.ColorRgba8 shadow = img.ColorRgba8(20, 10, 82, 84);
  final img.ColorRgba8 body = img.ColorRgba8(255, 247, 235, 255);
  final img.ColorRgba8 deepIndigo = img.ColorRgba8(55, 37, 162, 255);
  final img.ColorRgba8 gold = img.ColorRgba8(255, 199, 78, 255);
  final img.ColorRgba8 coral = img.ColorRgba8(255, 104, 128, 255);

  _drawGamepadSilhouette(image, yOffset: 15, color: shadow);
  _drawGamepadSilhouette(image, yOffset: 0, color: body);

  img.fillRect(
    image,
    x1: 478,
    y1: 414,
    x2: 548,
    y2: 460,
    radius: 23,
    color: deepIndigo,
  );

  img.fillRect(
    image,
    x1: 329,
    y1: 522,
    x2: 363,
    y2: 626,
    radius: 15,
    color: deepIndigo,
  );
  img.fillRect(
    image,
    x1: 294,
    y1: 557,
    x2: 398,
    y2: 591,
    radius: 15,
    color: deepIndigo,
  );

  img.fillCircle(
    image,
    x: 662,
    y: 548,
    radius: 26,
    color: gold,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 713,
    y: 591,
    radius: 26,
    color: coral,
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 655,
    y: 541,
    radius: 7,
    color: img.ColorRgba8(255, 255, 255, 120),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 706,
    y: 584,
    radius: 7,
    color: img.ColorRgba8(255, 255, 255, 110),
    antialias: true,
  );

  return image;
}

void _drawGamepadSilhouette(
  img.Image image, {
  required int yOffset,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: 256,
    y1: 432 + yOffset,
    x2: 768,
    y2: 692 + yOffset,
    radius: 118,
    color: color,
  );
  img.fillCircle(
    image,
    x: 338,
    y: 622 + yOffset,
    radius: 152,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 686,
    y: 622 + yOffset,
    radius: 152,
    color: color,
    antialias: true,
  );
}

void _drawCrescent(
  img.Image image, {
  required int outerX,
  required int outerY,
  required int outerRadius,
  required int cutX,
  required int cutY,
  required int cutRadius,
}) {
  final int outerR2 = outerRadius * outerRadius;
  final int cutR2 = cutRadius * cutRadius;
  const int samples = 3;
  final double step = 1 / samples;
  final int xStart = outerX - outerRadius - 1;
  final int xEnd = outerX + outerRadius + 1;
  final int yStart = outerY - outerRadius - 1;
  final int yEnd = outerY + outerRadius + 1;

  for (int y = yStart; y <= yEnd; y++) {
    for (int x = xStart; x <= xEnd; x++) {
      int hits = 0;
      for (int sy = 0; sy < samples; sy++) {
        final double py = y + (sy + 0.5) * step;
        final double dyOuter = py - outerY;
        final double dyCut = py - cutY;
        for (int sx = 0; sx < samples; sx++) {
          final double px = x + (sx + 0.5) * step;
          final double dxOuter = px - outerX;
          final double dxCut = px - cutX;
          final bool insideOuter =
              dxOuter * dxOuter + dyOuter * dyOuter <= outerR2;
          final bool insideCut = dxCut * dxCut + dyCut * dyCut <= cutR2;
          if (insideOuter && !insideCut) {
            hits++;
          }
        }
      }
      if (hits == 0) {
        continue;
      }
      final double coverage = hits / (samples * samples);
      final double t =
          ((y - (outerY - outerRadius)) / (2 * outerRadius)).clamp(0.0, 1.0);
      final int red = 255;
      final int green = (214 + (154 - 214) * t).round();
      final int blue = (116 + (56 - 116) * t).round();
      image.setPixelRgba(
        x,
        y,
        red,
        green,
        blue,
        (coverage * 255).round(),
      );
    }
  }
}

void _drawSparkle(
  img.Image image, {
  required double cx,
  required double cy,
  required double outer,
  required double inner,
  required img.Color color,
}) {
  final img.ColorRgba8 halo = img.ColorRgba8(
    color.r.toInt(),
    color.g.toInt(),
    color.b.toInt(),
    55,
  );
  img.fillPolygon(
    image,
    vertices: _sparkleVertices(cx, cy, outer * 1.18, inner * 1.3),
    color: halo,
  );
  img.fillPolygon(
    image,
    vertices: _sparkleVertices(cx, cy, outer, inner),
    color: color,
  );
}

List<img.Point> _sparkleVertices(
  double cx,
  double cy,
  double outer,
  double inner,
) {
  final List<img.Point> points = <img.Point>[];
  for (int i = 0; i < 8; i++) {
    final double angle = -math.pi / 2 + i * math.pi / 4;
    final double radius = i.isEven ? outer : inner;
    points.add(
      img.Point(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      ),
    );
  }
  return points;
}
