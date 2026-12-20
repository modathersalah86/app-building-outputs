import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 40-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(name, style);

  Directory('assets/icon').createSync(recursive: true);

  final legacy = _paintLegacy(palette);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(legacy));

  final foreground = _paintForeground(palette);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

class _Palette {
  const _Palette({
    required this.surface,
    required this.tint,
    required this.tintSoft,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.badgeAccent,
  });

  final img.Color surface;
  final img.Color tint;
  final img.Color tintSoft;
  final img.Color primary;
  final img.Color onPrimary;
  final img.Color accent;
  final img.Color badgeAccent;
}

int _stableHash(String value) {
  var hash = 7;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

_Palette _paletteFor(String name, String style) {
  final accents = <img.Color>[
    img.ColorRgba8(0xB2, 0x6A, 0x00, 0xFF),
    img.ColorRgba8(0xB5, 0x48, 0x6B, 0xFF),
    img.ColorRgba8(0x4F, 0x5B, 0xD5, 0xFF),
    img.ColorRgba8(0x2E, 0x7D, 0x32, 0xFF),
  ];
  final variant = _stableHash('${style.toLowerCase()}|${name.toLowerCase()}');
  return _Palette(
    surface: img.ColorRgba8(0xE6, 0xF3, 0xEF, 0xFF),
    tint: img.ColorRgba8(0xD2, 0xE9, 0xE4, 0xFF),
    tintSoft: img.ColorRgba8(0xDC, 0xEE, 0xEA, 0xFF),
    primary: img.ColorRgba8(0x00, 0x69, 0x6D, 0xFF),
    onPrimary: img.ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF),
    accent: accents[variant % accents.length],
    badgeAccent: img.ColorRgba8(0xF4, 0xC4, 0x6B, 0xFF),
  );
}

img.Image _paintLegacy(_Palette palette) {
  final image = img.Image(width: _canvasSize, height: _canvasSize);
  img.fill(image, color: palette.surface);
  img.fillCircle(
    image,
    x: 880,
    y: 930,
    radius: 500,
    color: palette.tint,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 120,
    y: 96,
    radius: 310,
    color: palette.tintSoft,
    antialias: true,
  );
  _drawMark(
    image,
    palette,
    centerX: 512,
    centerY: 512,
    radius: 232,
    ringWidth: 58,
    checkThickness: 48,
  );
  return image;
}

img.Image _paintForeground(_Palette palette) {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _fillDisc(image, 512, 512, 300, palette.primary);
  _fillDisc(image, 512, 512, 278, img.ColorRgba8(0x0B, 0x7A, 0x7E, 0xFF));
  _drawMark(
    image,
    palette,
    centerX: 512,
    centerY: 512,
    radius: 214,
    ringWidth: 54,
    checkThickness: 48,
    ringColor: palette.onPrimary,
    accentColor: palette.badgeAccent,
    checkColor: palette.onPrimary,
  );
  return image;
}

void _drawMark(
  img.Image image,
  _Palette palette, {
  required int centerX,
  required int centerY,
  required double radius,
  required double ringWidth,
  required double checkThickness,
  img.Color? ringColor,
  img.Color? accentColor,
  img.Color? checkColor,
}) {
  final ringPaint = ringColor ?? palette.primary;
  final dotPaint = accentColor ?? palette.accent;
  final checkPaint = checkColor ?? palette.onPrimary;
  final startAngle = -math.pi / 6;
  const sweep = 5 * math.pi / 3;
  _drawArc(
    image,
    centerX: centerX,
    centerY: centerY,
    radius: radius,
    width: ringWidth,
    startAngle: startAngle,
    sweepAngle: sweep,
    color: ringPaint,
  );

  final accentAngle = startAngle + sweep + (2 * math.pi - sweep) / 2;
  _fillDisc(
    image,
    (centerX + math.cos(accentAngle) * radius).round(),
    (centerY + math.sin(accentAngle) * radius).round(),
    ringWidth * 0.62,
    dotPaint,
  );

  final p1x = centerX - radius * 0.36;
  final p1y = centerY + radius * 0.02;
  final p2x = centerX - radius * 0.10;
  final p2y = centerY + radius * 0.28;
  final p3x = centerX + radius * 0.40;
  final p3y = centerY - radius * 0.26;

  _thickSegment(
    image,
    p1x,
    p1y,
    p2x,
    p2y,
    checkThickness,
    checkPaint,
  );
  _thickSegment(
    image,
    p2x,
    p2y,
    p3x,
    p3y,
    checkThickness,
    checkPaint,
  );
}

void _thickSegment(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final radius = thickness / 2;
  final minX = math.max(0, (math.min(x1, x2) - radius - 1).floor());
  final maxX =
      math.min(image.width - 1, (math.max(x1, x2) + radius + 1).ceil());
  final minY = math.max(0, (math.min(y1, y2) - radius - 1).floor());
  final maxY =
      math.min(image.height - 1, (math.max(y1, y2) + radius + 1).ceil());
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;

  for (var y = minY; y <= maxY; y += 1) {
    for (var x = minX; x <= maxX; x += 1) {
      final px = x + 0.5 - x1;
      final py = y + 0.5 - y1;
      final t = lengthSquared == 0
          ? 0.0
          : ((px * dx + py * dy) / lengthSquared).clamp(0.0, 1.0);
      final qx = px - dx * t;
      final qy = py - dy * t;
      final distance = math.sqrt(qx * qx + qy * qy);
      final coverage = _clamp01(radius - distance + 0.5);
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _fillDisc(
  img.Image image,
  int centerX,
  int centerY,
  double radius,
  img.Color color,
) {
  final minX = math.max(0, (centerX - radius - 1).floor());
  final maxX = math.min(image.width - 1, (centerX + radius + 1).ceil());
  final minY = math.max(0, (centerY - radius - 1).floor());
  final maxY = math.min(image.height - 1, (centerY + radius + 1).ceil());
  for (var y = minY; y <= maxY; y += 1) {
    for (var x = minX; x <= maxX; x += 1) {
      final dx = x + 0.5 - centerX;
      final dy = y + 0.5 - centerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = _clamp01(radius - distance + 0.5);
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _drawArc(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double radius,
  required double width,
  required double startAngle,
  required double sweepAngle,
  required img.Color color,
}) {
  final outer = radius + width / 2;
  final inner = radius - width / 2;
  final minX = math.max(0, (centerX - outer - 1).floor());
  final maxX = math.min(image.width - 1, (centerX + outer + 1).ceil());
  final minY = math.max(0, (centerY - outer - 1).floor());
  final maxY = math.min(image.height - 1, (centerY + outer + 1).ceil());

  for (var y = minY; y <= maxY; y += 1) {
    for (var x = minX; x <= maxX; x += 1) {
      final dx = x + 0.5 - centerX;
      final dy = y + 0.5 - centerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      var coverage = _clamp01(outer - distance) * _clamp01(distance - inner);
      if (coverage <= 0) {
        continue;
      }
      var relative = (math.atan2(dy, dx) - startAngle) % (2 * math.pi);
      if (relative < 0) {
        relative += 2 * math.pi;
      }
      if (relative > sweepAngle) {
        continue;
      }
      final distanceToEnd = (sweepAngle - relative) * distance;
      if (distanceToEnd < 1) {
        coverage *= _clamp01(distanceToEnd);
      }
      _blendPixel(image, x, y, color, coverage);
    }
  }

  final capRadius = width / 2;
  for (final angle in [startAngle, startAngle + sweepAngle]) {
    _fillDisc(
      image,
      (centerX + math.cos(angle) * radius).round(),
      (centerY + math.sin(angle) * radius).round(),
      capRadius,
      color,
    );
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  img.Color color,
  double coverage,
) {
  final amount = _clamp01(coverage) * color.aNormalized;
  if (amount <= 0) {
    return;
  }
  final destination = image.getPixel(x, y);
  final destinationAlpha = destination.aNormalized;
  final outAlpha = amount + destinationAlpha * (1 - amount);
  if (outAlpha <= 0) {
    return;
  }
  final inverse = destinationAlpha * (1 - amount);
  final red = (color.rNormalized * amount + destination.rNormalized * inverse) /
      outAlpha;
  final green =
      (color.gNormalized * amount + destination.gNormalized * inverse) /
          outAlpha;
  final blue =
      (color.bNormalized * amount + destination.bNormalized * inverse) /
          outAlpha;
  image.setPixelRgba(
    x,
    y,
    (red * 255).round().clamp(0, 255),
    (green * 255).round().clamp(0, 255),
    (blue * 255).round().clamp(0, 255),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);
