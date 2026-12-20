import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _center = 512;
const double _twoPi = math.pi * 2;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(style);

  final background = _newBuffer();
  _paintBackground(background, palette);
  _paintSymbol(background, scale: 1.0, palette: palette);

  final foreground = _newBuffer();
  _paintSymbol(foreground, scale: 0.8, palette: palette);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(_toImage(background)));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(_toImage(foreground)));

  stdout.writeln('Generated a $style icon for $displayName.');
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

_Rgb _hex(int value) => _Rgb(
      ((value >> 16) & 0xFF) / 255,
      ((value >> 8) & 0xFF) / 255,
      (value & 0xFF) / 255,
    );

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glowA,
    required this.glowB,
    required this.ring,
    required this.shadow,
    required this.check,
    required this.accent,
  });

  final _Rgb bgTop;
  final _Rgb bgBottom;
  final _Rgb glowA;
  final _Rgb glowB;
  final _Rgb ring;
  final _Rgb shadow;
  final _Rgb check;
  final _Rgb accent;
}

_Palette _paletteFor(String style) {
  final lower = style.toLowerCase();

  if (lower.contains('warm') ||
      lower.contains('playful') ||
      lower.contains('expressive')) {
    return _Palette(
      bgTop: _hex(0x6B2E1E),
      bgBottom: _hex(0x2F130C),
      glowA: _hex(0x7C3A27),
      glowB: _hex(0x4A1D12),
      ring: _hex(0xFFF5EA),
      shadow: _hex(0x2F130C),
      check: _hex(0xFFD166),
      accent: _hex(0x7BE0C3),
    );
  }

  if (lower.contains('cool') || lower.contains('ocean')) {
    return _Palette(
      bgTop: _hex(0x173B6B),
      bgBottom: _hex(0x0A1C36),
      glowA: _hex(0x1E4C85),
      glowB: _hex(0x102A4D),
      ring: _hex(0xF3F8FF),
      shadow: _hex(0x0A1C36),
      check: _hex(0x9BE7FF),
      accent: _hex(0xFFC48C),
    );
  }

  return _Palette(
    bgTop: _hex(0x0E5A54),
    bgBottom: _hex(0x062E2C),
    glowA: _hex(0x116B63),
    glowB: _hex(0x0A4843),
    ring: _hex(0xF2FFFC),
    shadow: _hex(0x062E2C),
    check: _hex(0x8DF0D0),
    accent: _hex(0xFFC56B),
  );
}

Float32List _newBuffer() => Float32List(_canvas * _canvas * 4);

void _paintBackground(Float32List buffer, _Palette palette) {
  for (var y = 0; y < _canvas; y++) {
    final t = y / (_canvas - 1);
    final base = _mix(palette.bgTop, palette.bgBottom, t);

    for (var x = 0; x < _canvas; x++) {
      final px = x + 0.5;
      final py = y + 0.5;

      final glowA = _glow(px - 880, py - 140, 300, 80) * 0.6;
      final glowB = _glow(px - 130, py - 930, 290, 80) * 0.55;

      var color = _mix(base, palette.glowA, glowA);
      color = _mix(color, palette.glowB, glowB);

      final index = (y * _canvas + x) * 4;
      buffer[index] = color.r;
      buffer[index + 1] = color.g;
      buffer[index + 2] = color.b;
      buffer[index + 3] = 1;
    }
  }
}

double _glow(double dx, double dy, double radius, double softness) {
  final distance = math.sqrt(dx * dx + dy * dy);
  final value = (radius + softness - distance) / (2 * softness);
  return value.clamp(0.0, 1.0);
}

void _paintSymbol(
  Float32List buffer, {
  required double scale,
  required _Palette palette,
}) {
  final radius = 300 * scale;
  final halfWidth = 32 * scale;
  final outline = 8 * scale;

  final start = -math.pi / 2;
  final sweep = math.pi * 5 / 3;

  final ringShape = _RingArc(
    centerX: _center.toDouble(),
    centerY: _center.toDouble(),
    radius: radius,
    halfWidth: halfWidth,
    start: start,
    sweep: sweep,
  );
  final ringShadow = _RingArc(
    centerX: _center.toDouble(),
    centerY: _center.toDouble(),
    radius: radius,
    halfWidth: halfWidth + outline,
    start: start,
    sweep: sweep,
  );

  final first = _Point(_center - 160 * scale, _center + 10 * scale);
  final middle = _Point(_center - 45 * scale, _center + 125 * scale);
  final last = _Point(_center + 160 * scale, _center - 120 * scale);

  final checkHalf = 36 * scale;
  final checkShape = _Union([
    _Capsule(first, middle, checkHalf),
    _Capsule(middle, last, checkHalf),
  ]);
  final checkShadow = _Union([
    _Capsule(first, middle, checkHalf + outline),
    _Capsule(middle, last, checkHalf + outline),
  ]);

  final endAngle = start + sweep;
  final knob = _Point(
    _center + radius * math.cos(endAngle),
    _center + radius * math.sin(endAngle),
  );

  _drawShape(buffer, ringShadow, palette.shadow, 0.55);
  _drawShape(buffer, checkShadow, palette.shadow, 0.55);
  _drawShape(buffer, ringShape, palette.ring, 1.0);
  _drawShape(
    buffer,
    _Disk(knob.x, knob.y, halfWidth * 0.62),
    palette.accent,
    1.0,
  );
  _drawShape(buffer, checkShape, palette.check, 1.0);
}

void _drawShape(
  Float32List buffer,
  _Shape shape,
  _Rgb color,
  double opacity,
) {
  final bounds = shape.bounds;
  final minX = math.max(0, bounds.minX.floor() - 1);
  final maxX = math.min(_canvas - 1, bounds.maxX.ceil() + 1);
  final minY = math.max(0, bounds.minY.floor() - 1);
  final maxY = math.min(_canvas - 1, bounds.maxY.ceil() + 1);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final distance = shape.distance(x + 0.5, y + 0.5);
      final coverage = ((0.875 - distance / 1.75).clamp(0.0, 1.0)) * opacity;
      if (coverage <= 0) {
        continue;
      }
      _blend(buffer, (y * _canvas + x) * 4, color, coverage);
    }
  }
}

void _blend(Float32List buffer, int index, _Rgb color, double alpha) {
  final destAlpha = buffer[index + 3];
  final outAlpha = alpha + destAlpha * (1 - alpha);
  if (outAlpha <= 0) {
    return;
  }
  final destWeight = destAlpha * (1 - alpha);
  buffer[index] = (color.r * alpha + buffer[index] * destWeight) / outAlpha;
  buffer[index + 1] =
      (color.g * alpha + buffer[index + 1] * destWeight) / outAlpha;
  buffer[index + 2] =
      (color.b * alpha + buffer[index + 2] * destWeight) / outAlpha;
  buffer[index + 3] = outAlpha;
}

img.Image _toImage(Float32List buffer) {
  final bytes = Uint8List(_canvas * _canvas * 4);
  for (var i = 0; i < buffer.length; i++) {
    bytes[i] = (buffer[i].clamp(0.0, 1.0) * 255).round();
  }
  return img.Image.fromBytes(
    width: _canvas,
    height: _canvas,
    bytes: bytes.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
}

_Rgb _mix(_Rgb from, _Rgb to, double t) {
  final amount = t.clamp(0.0, 1.0);
  return _Rgb(
    from.r + (to.r - from.r) * amount,
    from.g + (to.g - from.g) * amount,
    from.b + (to.b - from.b) * amount,
  );
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

class _Bounds {
  const _Bounds(this.minX, this.minY, this.maxX, this.maxY);

  final double minX;
  final double minY;
  final double maxX;
  final double maxY;
}

abstract class _Shape {
  _Bounds get bounds;

  double distance(double x, double y);
}

class _Disk extends _Shape {
  _Disk(this.centerX, this.centerY, this.radius);

  final double centerX;
  final double centerY;
  final double radius;

  @override
  _Bounds get bounds => _Bounds(
        centerX - radius,
        centerY - radius,
        centerX + radius,
        centerY + radius,
      );

  @override
  double distance(double x, double y) {
    final dx = x - centerX;
    final dy = y - centerY;
    return math.sqrt(dx * dx + dy * dy) - radius;
  }
}

class _RingArc extends _Shape {
  _RingArc({
    required this.centerX,
    required this.centerY,
    required this.radius,
    required this.halfWidth,
    required this.start,
    required this.sweep,
  })  : startX = centerX + radius * math.cos(start),
        startY = centerY + radius * math.sin(start),
        endX = centerX + radius * math.cos(start + sweep),
        endY = centerY + radius * math.sin(start + sweep);

  final double centerX;
  final double centerY;
  final double radius;
  final double halfWidth;
  final double start;
  final double sweep;
  final double startX;
  final double startY;
  final double endX;
  final double endY;

  @override
  _Bounds get bounds => _Bounds(
        centerX - radius - halfWidth,
        centerY - radius - halfWidth,
        centerX + radius + halfWidth,
        centerY + radius + halfWidth,
      );

  @override
  double distance(double x, double y) {
    final dx = x - centerX;
    final dy = y - centerY;
    final length = math.sqrt(dx * dx + dy * dy);
    final angle = (math.atan2(dy, dx) - start) % _twoPi;

    if (angle <= sweep) {
      return (length - radius).abs() - halfWidth;
    }

    final startDx = x - startX;
    final startDy = y - startY;
    final endDx = x - endX;
    final endDy = y - endY;

    final startDistance = math.sqrt(startDx * startDx + startDy * startDy);
    final endDistance = math.sqrt(endDx * endDx + endDy * endDy);

    return math.min(startDistance, endDistance) - halfWidth;
  }
}

class _Capsule extends _Shape {
  _Capsule(this.first, this.second, this.halfWidth);

  final _Point first;
  final _Point second;
  final double halfWidth;

  @override
  _Bounds get bounds => _Bounds(
        math.min(first.x, second.x) - halfWidth,
        math.min(first.y, second.y) - halfWidth,
        math.max(first.x, second.x) + halfWidth,
        math.max(first.y, second.y) + halfWidth,
      );

  @override
  double distance(double x, double y) {
    final dx = second.x - first.x;
    final dy = second.y - first.y;
    final lengthSquared = dx * dx + dy * dy;

    var t = 0.0;
    if (lengthSquared > 0) {
      t = (((x - first.x) * dx + (y - first.y) * dy) / lengthSquared)
          .clamp(0.0, 1.0);
    }

    final closestX = first.x + dx * t;
    final closestY = first.y + dy * t;
    final offsetX = x - closestX;
    final offsetY = y - closestY;

    return math.sqrt(offsetX * offsetX + offsetY * offsetY) - halfWidth;
  }
}

class _Union extends _Shape {
  _Union(this.shapes);

  final List<_Shape> shapes;

  @override
  _Bounds get bounds {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = -double.infinity;
    var maxY = -double.infinity;

    for (final shape in shapes) {
      final shapeBounds = shape.bounds;
      minX = math.min(minX, shapeBounds.minX);
      minY = math.min(minY, shapeBounds.minY);
      maxX = math.max(maxX, shapeBounds.maxX);
      maxY = math.max(maxY, shapeBounds.maxY);
    }

    return _Bounds(minX, minY, maxX, maxY);
  }

  @override
  double distance(double x, double y) {
    var best = double.infinity;
    for (final shape in shapes) {
      best = math.min(best, shape.distance(x, y));
    }
    return best;
  }
}
