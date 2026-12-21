import 'dart:math' as math;
import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1].toLowerCase();
  final palette = _Palette.forNameAndStyle(name, style);

  final opaque = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawBackground(opaque, palette);
  _drawSymbol(opaque, palette, withShadow: true);
  _writePng(opaque, 'assets/icon/app_icon.png');

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, withShadow: false);
  _writePng(foreground, 'assets/icon/app_icon_foreground.png');
}

void _writePng(img.Image image, String path) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image, level: 9));
}

void _drawBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final color = _lerpColor(palette.backgroundTop, palette.backgroundBottom, t);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: color,
      alphaBlend: false,
    );
  }

  for (var i = 0; i < 22; i++) {
    final radius = 640 - i * 26;
    img.fillCircle(
      image,
      x: 188,
      y: 148,
      radius: radius,
      color: _rgba(palette.glow, 5),
      antialias: true,
    );
  }

  for (var i = 0; i < 18; i++) {
    final radius = 420 - i * 22;
    img.fillCircle(
      image,
      x: 890,
      y: 900,
      radius: radius,
      color: _rgba(palette.accent, 4),
      antialias: true,
    );
  }

  img.drawCircle(
    image,
    x: 512,
    y: 512,
    radius: 444,
    color: _rgba(0xFFFFFF, 18),
    antialias: true,
  );
  for (var i = 0; i < 5; i++) {
    img.drawCircle(
      image,
      x: 512,
      y: 512,
      radius: 444 + i,
      color: _rgba(0xFFFFFF, 5),
      antialias: true,
    );
  }
}

void _drawSymbol(img.Image image, _Palette palette, {required bool withShadow}) {
  const center = 512;
  const ringRadius = 294;

  _drawRingArc(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    startAngle: -math.pi / 2,
    sweepAngle: math.pi * 2,
    thickness: 24,
    color: _rgba(palette.ringTrack, 58),
  );

  if (withShadow) {
    img.fillRect(
      image,
      x1: 352,
      y1: 324,
      x2: 692,
      y2: 746,
      radius: 48,
      color: _rgba(0x00100D, 80),
    );
    img.fillRect(
      image,
      x1: 346,
      y1: 316,
      x2: 686,
      y2: 736,
      radius: 48,
      color: _rgba(0x000000, 42),
    );
  }

  img.fillRect(
    image,
    x1: 342,
    y1: 306,
    x2: 682,
    y2: 726,
    radius: 48,
    color: img.ColorRgba8(
      palette.card.$1,
      palette.card.$2,
      palette.card.$3,
      255,
    ),
  );

  _drawRingArc(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    startAngle: -math.pi / 2,
    sweepAngle: math.pi * 2 * 0.68,
    thickness: 24,
    color: _rgba(palette.accent, 255),
  );
  _roundCap(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    angle: -math.pi / 2,
    capRadius: 12,
    color: palette.accent,
  );
  _roundCap(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    angle: -math.pi / 2 + math.pi * 2 * 0.68,
    capRadius: 12,
    color: palette.accent,
  );

  final cardInk = palette.cardInk;
  final mutedLine = _rgba(palette.cardLine, 255);

  img.fillCircle(
    image,
    x: 512,
    y: 306,
    radius: 40,
    color: _rgba(palette.cardShadow, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 300,
    radius: 38,
    color: _rgba(palette.accentDeep, 255),
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: 512,
    centerY: 300,
    size: 30,
    color: _rgba(palette.checkOnAccent, 255),
    thickness: 9,
  );

  final rows = [
    (y: 404, checked: true, color: palette.accent, lineEnd: 632),
    (y: 512, checked: true, color: palette.success, lineEnd: 632),
    (y: 620, checked: false, color: palette.cardLine, lineEnd: 592),
  ];

  for (final row in rows) {
    final boxX = 420;
    final boxY = row.y;
    final boxColor = row.color;

    if (row.checked) {
      img.fillCircle(
        image,
        x: boxX,
        y: boxY,
        radius: 29,
        color: _rgba(boxColor, 255),
        antialias: true,
      );
      _drawCheck(
        image,
        centerX: boxX,
        centerY: boxY,
        size: 24,
        color: _rgba(row.y == 512 ? palette.checkOnSuccess : cardInk, 255),
        thickness: 8,
      );
    } else {
      for (var i = 0; i < 8; i++) {
        img.drawCircle(
          image,
          x: boxX,
          y: boxY,
          radius: 26 + i,
          color: _rgba(palette.cardLine, 255),
          antialias: true,
        );
      }
      img.fillCircle(
        image,
        x: boxX,
        y: boxY,
        radius: 17,
        color: img.ColorRgba8(
          palette.card.$1,
          palette.card.$2,
          palette.card.$3,
          255,
        ),
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: 474,
      y1: row.y - 12,
      x2: row.lineEnd,
      y2: row.y + 12,
      radius: 12,
      color: row.checked ? _rgba(cardInk, 228) : mutedLine,
    );
  }

  img.fillCircle(
    image,
    x: 620,
    y: 676,
    radius: 12,
    color: _rgba(palette.accentDeep, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 652,
    y: 676,
    radius: 12,
    color: _rgba(palette.cardLine, 255),
    antialias: true,
  );
}

void _drawRingArc(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required double startAngle,
  required double sweepAngle,
  required int thickness,
  required img.Color color,
}) {
  final halfThickness = thickness / 2;
  final outer = radius + halfThickness + 1;
  final minX = (centerX - outer).floor().clamp(0, image.width - 1);
  final maxX = (centerX + outer).ceil().clamp(0, image.width - 1);
  final minY = (centerY - outer).floor().clamp(0, image.height - 1);
  final maxY = (centerY + outer).ceil().clamp(0, image.height - 1);
  final direction = sweepAngle >= 0 ? 1 : -1;
  final sweep = sweepAngle.abs();
  final fullRing = sweep >= math.pi * 2 - 1e-6;

  for (var y = minY; y <= maxY; y++) {
    final dy = y - centerY;
    for (var x = minX; x <= maxX; x++) {
      final dx = x - centerX;
      final distance = math.sqrt(dx * dx + dy * dy);
      final radialDistance = (distance - radius).abs();
      var coverage = (halfThickness + 0.5 - radialDistance).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }

      if (!fullRing) {
        final angle = math.atan2(dy.toDouble(), dx.toDouble());
        var delta = (angle - startAngle) * direction;
        delta %= math.pi * 2;
        if (delta < 0) {
          delta += math.pi * 2;
        }
        final edgeDistance = math.min(delta, sweep - delta);
        if (edgeDistance < 0) {
          continue;
        }
        coverage *= (edgeDistance * radius + 0.5).clamp(0.0, 1.0);
        if (coverage <= 0) {
          continue;
        }
      }

      _blendPixel(image, x, y, color, coverage);
    }
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  img.Color source,
  double coverage,
) {
  final pixel = image.getPixel(x, y);
  final sourceAlpha = source.aNormalized * coverage;
  if (sourceAlpha <= 0) {
    return;
  }
  final destinationAlpha = pixel.aNormalized;
  final outputAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
  if (outputAlpha <= 0) {
    return;
  }

  final inverse = destinationAlpha * (1 - sourceAlpha);
  final red = (source.rNormalized * sourceAlpha + pixel.rNormalized * inverse) / outputAlpha;
  final green = (source.gNormalized * sourceAlpha + pixel.gNormalized * inverse) / outputAlpha;
  final blue = (source.bNormalized * sourceAlpha + pixel.bNormalized * inverse) / outputAlpha;

  pixel
    ..rNormalized = red
    ..gNormalized = green
    ..bNormalized = blue
    ..aNormalized = outputAlpha;
}

void _roundCap(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required double angle,
  required int capRadius,
  required int color,
}) {
  img.fillCircle(
    image,
    x: centerX + (radius * math.cos(angle)).round(),
    y: centerY + (radius * math.sin(angle)).round(),
    radius: capRadius,
    color: _rgba(color, 255),
    antialias: true,
  );
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double size,
  required img.Color color,
  required int thickness,
}) {
  final x1 = centerX - (size * 0.48).round();
  final y1 = centerY + (size * 0.02).round();
  final x2 = centerX - (size * 0.08).round();
  final y2 = centerY + (size * 0.38).round();
  final x3 = centerX + (size * 0.52).round();
  final y3 = centerY - (size * 0.38).round();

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
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final dotRadius = (thickness / 2).floor();
  for (final point in [(x1, y1), (x2, y2), (x3, y3)]) {
    img.fillCircle(
      image,
      x: point.$1,
      y: point.$2,
      radius: dotRadius,
      color: color,
      antialias: true,
    );
  }
}

img.Color _lerpColor(int a, int b, double t) {
  final ar = (a >> 16) & 0xFF;
  final ag = (a >> 8) & 0xFF;
  final ab = a & 0xFF;
  final br = (b >> 16) & 0xFF;
  final bg = (b >> 8) & 0xFF;
  final bb = b & 0xFF;
  return img.ColorRgba8(
    (ar + (br - ar) * t).round(),
    (ag + (bg - ag) * t).round(),
    (ab + (bb - ab) * t).round(),
    255,
  );
}

img.Color _rgba(int hex, int alpha) {
  return img.ColorRgba8((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF, alpha);
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.glow,
    required this.ringTrack,
    required this.card,
    required this.cardInk,
    required this.cardLine,
    required this.cardShadow,
    required this.accent,
    required this.accentDeep,
    required this.success,
    required this.checkOnAccent,
    required this.checkOnSuccess,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int glow;
  final int ringTrack;
  final (int, int, int) card;
  final int cardInk;
  final int cardLine;
  final int cardShadow;
  final int accent;
  final int accentDeep;
  final int success;
  final int checkOnAccent;
  final int checkOnSuccess;

  static const _accents = [
    (0xFFB36B, 0xE8674A),
    (0xF6C453, 0xD8991F),
    (0xF3A6B8, 0xC95F7C),
    (0x8FD3E8, 0x3F8FAD),
  ];

  static _Palette forNameAndStyle(String name, String style) {
    final hash = _stableHash('$name|$style');
    final accent = _accents[hash % _accents.length];
    return _Palette(
      backgroundTop: 0x123F38,
      backgroundBottom: 0x082A25,
      glow: 0x57D6B5,
      ringTrack: 0xFFFFFF,
      card: (255, 246, 226),
      cardInk: 0x143D36,
      cardLine: 0xC9BDA5,
      cardShadow: 0xD7C8AB,
      accent: accent.$1,
      accentDeep: accent.$2,
      success: 0x4FC3A1,
      checkOnAccent: 0x143D36,
      checkOnSuccess: 0x082A25,
    );
  }
}
