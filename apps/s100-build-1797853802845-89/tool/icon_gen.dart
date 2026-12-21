import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

int _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _rgb(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

void _verticalGradient(
  img.Image image,
  int topR,
  int topG,
  int topB,
  int bottomR,
  int bottomG,
  int bottomB,
) {
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final r = (topR + (bottomR - topR) * t).round();
    final g = (topG + (bottomG - topG) * t).round();
    final b = (topB + (bottomB - topB) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: _rgb(r, g, b),
    );
  }
}

void _stroke(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int width,
) {
  final dx = (x2 - x1).toDouble();
  final dy = (y2 - y1).toDouble();
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, distance.ceil());
  final radius = (width / 2).round();
  for (var index = 0; index <= steps; index++) {
    final t = index / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _arcRing(
  img.Image image, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required double startDegrees,
  required double endDegrees,
  required img.Color color,
}) {
  final half = thickness ~/ 2;
  for (var degrees = startDegrees;
      degrees <= endDegrees;
      degrees += 0.2) {
    final radians = degrees * math.pi / 180.0;
    final x = (cx + radius * math.cos(radians)).round();
    final y = (cy + radius * math.sin(radians)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: half,
      color: color,
      antialias: true,
    );
  }
}

void _sparkle(
  img.Image image,
  int cx,
  int cy,
  int arm,
  int width,
  img.Color color,
) {
  _stroke(image, cx - arm, cy, cx + arm, cy, color, width);
  _stroke(image, cx, cy - arm, cx, cy + arm, color, width);
}

void _drawCheckmark(img.Image image, img.Color color, int width) {
  _stroke(image, 402, 520, 484, 604, color, width);
  _stroke(image, 484, 604, 652, 420, color, width);
}

img.Image _buildIcon({
  required String name,
  required String style,
  required bool transparentBackground,
}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  final hash = _stableHash('$name|$style');
  final accents = <List<int>>[
    <int>[255, 200, 87],
    <int>[255, 138, 101],
    <int>[127, 216, 255],
  ];
  final accent = accents[hash % accents.length];
  final accentColor = _rgb(accent[0], accent[1], accent[2]);
  final gap = 58 + (hash >> 8) % 28;

  if (transparentBackground) {
    img.fill(image, color: _rgb(0, 0, 0, 0));
  } else {
    _verticalGradient(image, 14, 92, 71, 8, 59, 46);
    img.fillCircle(
      image,
      x: 512,
      y: 540,
      radius: 430,
      color: _rgb(17, 106, 82),
      antialias: true,
    );
  }

  final ringColor = _rgb(244, 251, 247);
  final discColor = _rgb(9, 73, 56);
  final checkColor = _rgb(255, 255, 255);

  _arcRing(
    image,
    cx: 512,
    cy: 512,
    radius: 300,
    thickness: 44,
    startDegrees: -90.0,
    endDegrees: (270 - gap).toDouble(),
    color: ringColor,
  );

  final endRadians = (270 - gap) * math.pi / 180.0;
  final headX = (512 + 300 * math.cos(endRadians)).round();
  final headY = (512 + 300 * math.sin(endRadians)).round();
  img.fillCircle(
    image,
    x: headX,
    y: headY,
    radius: 32,
    color: accentColor,
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 246,
    color: discColor,
    antialias: true,
  );

  _drawCheckmark(image, checkColor, 58);

  _sparkle(image, 768, 250, 34, 16, accentColor);

  return image;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);

  final appIcon = _buildIcon(
    name: name,
    style: style,
    transparentBackground: false,
  );
  final foregroundIcon = _buildIcon(
    name: name,
    style: style,
    transparentBackground: true,
  );

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundIcon));

  stdout.writeln(
    'Generated icon for "$name" ($style): '
    'assets/icon/app_icon.png and assets/icon/app_icon_foreground.png',
  );
}
