import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _scale = 3;

const List<int> _bases = <int>[0xFF15382A, 0xFF1B3A2F, 0xFF1E3B33];
const List<int> _accents = <int>[0xFFA9E8C3, 0xFFF5C99B, 0xFFA8D8F0];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 35-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final hash = _hash('$name|$style');

  final base = _bases[(hash ~/ 7) % _bases.length];
  final accent = _color(_accents[hash % _accents.length]);
  final cream = img.ColorRgba8(0xF7, 0xF2, 0xE6, 0xFF);
  final deepGreen = _shade(base, -0.45);

  final opaque = _renderOpaque(
    base: base,
    accent: accent,
    cream: cream,
    deepGreen: deepGreen,
    hash: hash,
  );
  final foreground = _renderForeground(
    accent: accent,
    cream: cream,
    deepGreen: deepGreen,
    hash: hash,
  );

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

img.Image _renderOpaque({
  required int base,
  required img.Color accent,
  required img.Color cream,
  required img.Color deepGreen,
  required int hash,
}) {
  const size = _outputSize * _scale;
  final image = img.Image(width: size, height: size, numChannels: 4);
  img.fill(image, color: _color(base));

  img.fillCircle(
    image,
    x: (size * 0.84).round(),
    y: (size * 0.14).round(),
    radius: (size * 0.38).round(),
    color: _shade(base, 0.10),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: (size * 0.10).round(),
    y: (size * 0.92).round(),
    radius: (size * 0.30).round(),
    color: _shade(base, -0.15),
    antialias: true,
  );

  _drawBadge(
    image,
    size: size,
    discRadius: size * 0.305,
    arcRadius: size * 0.358,
    arcStroke: size * 0.030,
    cream: cream,
    accent: accent,
    deepGreen: deepGreen,
    hash: hash,
  );

  return img.copyResize(
    image,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );
}

img.Image _renderForeground({
  required img.Color accent,
  required img.Color cream,
  required img.Color deepGreen,
  required int hash,
}) {
  const size = _outputSize * _scale;
  final image = img.Image(width: size, height: size, numChannels: 4);
  // Transparent, cream-tinted canvas keeps resized edges clean.
  img.fill(image, color: img.ColorRgba8(0xF7, 0xF2, 0xE6, 0x00));

  // Everything stays inside the central 66% adaptive safe zone.
  _drawBadge(
    image,
    size: size,
    discRadius: size * 0.228,
    arcRadius: size * 0.264,
    arcStroke: size * 0.022,
    cream: cream,
    accent: accent,
    deepGreen: deepGreen,
    hash: hash,
  );

  return img.copyResize(
    image,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );
}

void _drawBadge(
  img.Image image, {
  required int size,
  required double discRadius,
  required double arcRadius,
  required double arcStroke,
  required img.Color cream,
  required img.Color accent,
  required img.Color deepGreen,
  required int hash,
}) {
  final cx = size / 2;
  final cy = size / 2;

  final gapCenter = -70.0 + (hash % 41).toDouble();
  const gap = 62.0;
  final start = gapCenter + gap / 2;

  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: arcRadius,
    stroke: arcStroke,
    startDegrees: start,
    sweepDegrees: 360 - gap,
    color: accent,
  );

  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: discRadius.round(),
    color: cream,
    antialias: true,
  );

  _drawCheck(
    image,
    cx: cx,
    cy: cy,
    scale: discRadius / 310.0,
    color: deepGreen,
  );
}

void _drawArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double stroke,
  required double startDegrees,
  required double sweepDegrees,
  required img.Color color,
}) {
  final steps = math.max(8, (sweepDegrees / 1.2).round());
  for (var i = 0; i <= steps; i++) {
    final angle = (startDegrees + sweepDegrees * i / steps) * math.pi / 180.0;
    final x = (cx + radius * math.cos(angle)).round();
    final y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: math.max(1, (stroke / 2).round()),
      color: color,
      antialias: true,
    );
  }
}

void _drawCheck(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required img.Color color,
}) {
  final thickness = (64 * scale).round().clamp(1, 200);
  final p1 = (cx - 118 * scale, cy - 2 * scale);
  final p2 = (cx - 22 * scale, cy + 96 * scale);
  final p3 = (cx + 130 * scale, cy - 100 * scale);

  _drawStrokeSegment(image, p1, p2, thickness / 2, color);
  _drawStrokeSegment(image, p2, p3, thickness / 2, color);
}

void _drawStrokeSegment(
  img.Image image,
  (double, double) from,
  (double, double) to,
  double radius,
  img.Color color,
) {
  final dx = to.$1 - from.$1;
  final dy = to.$2 - from.$2;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / math.max(1.0, radius * 0.25)).ceil());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      image,
      x: (from.$1 + dx * t).round(),
      y: (from.$2 + dy * t).round(),
      radius: math.max(1, radius.round()),
      color: color,
      antialias: true,
    );
  }
}

int _hash(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Color _color(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

img.Color _shade(int argb, double amount) {
  int channel(int c) {
    final value = amount >= 0 ? c + (255 - c) * amount : c * (1 + amount);
    return value.round().clamp(0, 255);
  }

  return img.ColorRgba8(
    channel((argb >> 16) & 0xFF),
    channel((argb >> 8) & 0xFF),
    channel(argb & 0xFF),
    255,
  );
}
