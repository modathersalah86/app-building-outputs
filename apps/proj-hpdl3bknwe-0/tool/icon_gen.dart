import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'طقس السودان';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _hash('$name|$style');

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }

  final appIcon = _renderOpaque(seed);
  final foreground = _renderForeground(seed);

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

int _hash(String value) {
  var hash = 17;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _hex(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

img.ColorRgba8 _mix(int top, int bottom, double t) {
  int channel(int shift) {
    final a = (top >> shift) & 0xFF;
    final b = (bottom >> shift) & 0xFF;
    return (a * (1 - t) + b * t).round();
  }

  return img.ColorRgba8(channel(16), channel(8), channel(0), 255);
}

img.Image _renderOpaque(int seed) {
  final image = img.Image(width: _canvasSize, height: _canvasSize, numChannels: 4);

  for (var y = 0; y < _canvasSize; y++) {
    final t = y / (_canvasSize - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: _mix(0x0D7772, 0x062C37, t),
    );
  }

  img.fillCircle(
    image,
    x: 350,
    y: 330,
    radius: 370,
    color: _hex(0xFFFFFF, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 470,
    radius: 300,
    color: _hex(0xFFD27D, 12),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 160,
    y: 1230,
    radius: 480,
    color: _hex(0x0F6664),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 860,
    y: 1300,
    radius: 520,
    color: _hex(0x0A4E54),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 1430,
    radius: 560,
    color: _hex(0x083E46),
    antialias: true,
  );

  _drawEmblem(image, seed);
  return image;
}

img.Image _renderForeground(int seed) {
  final image = img.Image(width: _canvasSize, height: _canvasSize, numChannels: 4);
  _drawEmblem(image, seed);
  return image;
}

void _drawEmblem(img.Image image, int seed) {
  const sunX = 450;
  const sunY = 430;
  const rayCount = 8;

  final rotation = ((seed % 9) - 4) * 0.012;
  final gold = _hex(0xFFC552);
  final goldLight = _hex(0xFFE08A, 140);
  final cream = _hex(0xFCF7EA);
  final shadow = _hex(0x03272F, 70);
  final sand = _hex(0xF4D7A0);
  final nile = _hex(0x86DDD5);

  img.fillCircle(
    image,
    x: sunX,
    y: sunY,
    radius: 236,
    color: _hex(0xFFD27D, 26),
    antialias: true,
  );

  for (var i = 0; i < rayCount; i++) {
    final angle = -math.pi / 2 + rotation + i * (2 * math.pi / rayCount);
    const steps = 8;
    for (var step = 0; step <= steps; step++) {
      final distance = 156 + (204 - 156) * (step / steps);
      final x = (sunX + math.cos(angle) * distance).round();
      final y = (sunY + math.sin(angle) * distance).round();
      img.fillCircle(
        image,
        x: x,
        y: y,
        radius: 17,
        color: gold,
        antialias: true,
      );
    }
  }

  img.fillCircle(
    image,
    x: sunX,
    y: sunY,
    radius: 122,
    color: _hex(0xFFC24A),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: sunX - 30,
    y: sunY - 34,
    radius: 78,
    color: goldLight,
    antialias: true,
  );

  void cloud({required int dx, required int dy, required img.Color color}) {
    img.fillRect(
      image,
      x1: 336 + dx,
      y1: 612 + dy,
      x2: 790 + dx,
      y2: 722 + dy,
      radius: 55,
      color: color,
    );
    img.fillCircle(
      image,
      x: 452 + dx,
      y: 614 + dy,
      radius: 68,
      color: color,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 566 + dx,
      y: 572 + dy,
      radius: 92,
      color: color,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 682 + dx,
      y: 618 + dy,
      radius: 66,
      color: color,
      antialias: true,
    );
  }

  cloud(dx: 0, dy: 14, color: shadow);
  cloud(dx: 0, dy: 0, color: cream);

  void wave({
    required double yBase,
    required double amplitude,
    required double phase,
    required double thickness,
    required int x0,
    required int x1,
    required img.Color color,
  }) {
    const steps = 56;
    double? previousX;
    double? previousY;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = x0 + (x1 - x0) * t;
      final y = yBase +
          math.sin(t * math.pi * 2 * 0.9 + phase) * amplitude +
          (t - 0.5) * -6;
      if (previousX != null && previousY != null) {
        img.drawLine(
          image,
          x1: previousX.round(),
          y1: previousY.round(),
          x2: x.round(),
          y2: y.round(),
          color: color,
          thickness: thickness,
          antialias: true,
        );
      }
      img.fillCircle(
        image,
        x: x.round(),
        y: y.round(),
        radius: (thickness / 2).round(),
        color: color,
        antialias: true,
      );
      previousX = x;
      previousY = y;
    }
  }

  wave(
    yBase: 774,
    amplitude: 13,
    phase: 0.7 + rotation,
    thickness: 26,
    x0: 260,
    x1: 778,
    color: sand,
  );
  wave(
    yBase: 812,
    amplitude: 10,
    phase: 2.3 + rotation,
    thickness: 22,
    x0: 304,
    x1: 764,
    color: nile,
  );
}
