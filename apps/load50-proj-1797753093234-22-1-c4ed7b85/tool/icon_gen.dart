import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _center = _size ~/ 2;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 22-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = name.codeUnits.fold<int>(
    7,
    (value, code) => (value * 31 + code) & 0x7fffffff,
  );
  final accent = style.toLowerCase().contains('warm')
      ? img.ColorRgba8(255, 154, 108, 255)
      : img.ColorRgba8(84, 216, 160, 255);
  final sweep = 3.85 + (seed % 55) / 100;

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(icon);
  _paintBadge(icon, accent: accent, sweep: sweep, withHalo: false);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintBadge(foreground, accent: accent, sweep: sweep, withHalo: true);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated habit-check icon for "$name" in $style style '
    '(${directory.path}/app_icon.png).',
  );
}

void _paintBackground(img.Image image) {
  const top = (27, 33, 88);
  const bottom = (86, 101, 232);
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(
        _mix(top.$1, bottom.$1, t),
        _mix(top.$2, bottom.$2, t),
        _mix(top.$3, bottom.$3, t),
        255,
      ),
    );
  }

  img.fillCircle(
    image,
    x: 842,
    y: 168,
    radius: 336,
    color: img.ColorRgba8(186, 196, 255, 30),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 144,
    y: 902,
    radius: 268,
    color: img.ColorRgba8(84, 216, 160, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 852,
    y: 884,
    radius: 86,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
}

void _paintBadge(
  img.Image image, {
  required img.Color accent,
  required double sweep,
  required bool withHalo,
}) {
  if (withHalo) {
    img.fillCircle(
      image,
      x: _center,
      y: _center,
      radius: 312,
      color: img.ColorRgba8(12, 18, 54, 110),
      antialias: true,
    );
  } else {
    img.fillCircle(
      image,
      x: _center,
      y: _center + 18,
      radius: 318,
      color: img.ColorRgba8(7, 11, 38, 72),
      antialias: true,
    );
  }

  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 300,
    color: img.ColorRgba8(255, 255, 255, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: 238,
    color: img.ColorRgba8(30, 38, 94, 255),
    antialias: true,
  );

  _drawArc(
    image,
    radius: 269,
    start: -math.pi / 2,
    sweep: sweep,
    thickness: 34,
    color: accent,
  );
  _drawCheck(image);
}

void _drawArc(
  img.Image image, {
  required double radius,
  required double start,
  required double sweep,
  required double thickness,
  required img.Color color,
}) {
  final arcLength = (sweep * radius).abs();
  final steps = (arcLength / 2).ceil().clamp(24, 900);
  final capRadius = (thickness / 2).round();

  for (var step = 0; step <= steps; step++) {
    final angle = start + sweep * step / steps;
    img.fillCircle(
      image,
      x: (_center + math.cos(angle) * radius).round(),
      y: (_center + math.sin(angle) * radius).round(),
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}

void _drawCheck(img.Image image) {
  final white = img.ColorRgba8(255, 255, 255, 255);
  const points = <(int, int)>[(398, 520), (480, 602), (648, 416)];
  const thickness = 56;

  for (var index = 0; index < points.length - 1; index++) {
    _stampSegment(
      image,
      start: points[index],
      end: points[index + 1],
      thickness: thickness,
      color: white,
    );
  }
}

void _stampSegment(
  img.Image image, {
  required (int, int) start,
  required (int, int) end,
  required int thickness,
  required img.Color color,
}) {
  final dx = end.$1 - start.$1;
  final dy = end.$2 - start.$2;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = (length / 2).ceil().clamp(1, 600);
  final radius = thickness / 2;

  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    img.fillCircle(
      image,
      x: (start.$1 + dx * t).round(),
      y: (start.$2 + dy * t).round(),
      radius: radius.round(),
      color: color,
      antialias: true,
    );
  }
}

int _mix(int start, int end, double amount) {
  return (start + (end - start) * amount).round();
}
