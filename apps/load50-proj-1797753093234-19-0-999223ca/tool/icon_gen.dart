import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;
const int _canvasSize = _outputSize * _supersample;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0].trim() : '';
  final style = args.length > 1 ? args[1].trim() : '';

  if (displayName.isEmpty || style.isEmpty) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display-name> "<style>"',
    );
    exitCode = 64;
    return;
  }

  final seed = _stableHash('$displayName|$style');

  final background = _createBackground(seed);
  _drawSymbol(background);

  final foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  _drawSymbol(foreground);

  final icon = _downsample(background);
  final iconForeground = _downsample(foreground);

  for (var y = 0; y < icon.height; y++) {
    for (var x = 0; x < icon.width; x++) {
      final pixel = icon.getPixel(x, y);
      icon.setPixelRgba(
        x,
        y,
        pixel.r.toInt(),
        pixel.g.toInt(),
        pixel.b.toInt(),
        255,
      );
    }
  }

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(iconForeground));

  stdout
    ..writeln(
      'Generated app_icon.png and app_icon_foreground.png '
      'for "$displayName" ($style).',
    )
    ..writeln('Seed: $seed');
}

int _u(num logical) => (logical * _supersample).round();

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

img.Image _createBackground(int seed) {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  final mirror = seed.isEven;
  final glowX = mirror ? 0.22 : 0.78;
  const glowY = 0.16;

  const start = _Rgb(0, 114, 97);
  const end = _Rgb(0, 44, 39);
  const glowColor = _Rgb(53, 188, 162);

  for (var y = 0; y < _canvasSize; y++) {
    final fy = y / (_canvasSize - 1);
    for (var x = 0; x < _canvasSize; x++) {
      final fx = x / (_canvasSize - 1);
      final t = (0.56 * fx + 0.44 * fy).clamp(0.0, 1.0);
      final base = _Rgb.lerp(start, end, t);

      final dx = (fx - glowX) / 0.68;
      final dy = (fy - glowY) / 0.68;
      final distanceSquared = dx * dx + dy * dy;
      final glow = distanceSquared >= 1
          ? 0.0
          : math.pow(1 - distanceSquared, 2.4).toDouble() * 0.26;
      final color = _Rgb.lerp(base, glowColor, glow);

      image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
    }
  }

  final lightCx = mirror ? 132.0 : 892.0;
  img.fillCircle(
    image,
    x: _u(lightCx),
    y: _u(138),
    radius: _u(318),
    color: _rgba(63, 190, 164, 86),
  );

  final darkCx = mirror ? 900.0 : 124.0;
  img.fillCircle(
    image,
    x: _u(darkCx),
    y: _u(918),
    radius: _u(236),
    color: _rgba(0, 28, 24, 112),
  );

  final accentCx = mirror ? 154.0 : 870.0;
  img.fillCircle(
    image,
    x: _u(accentCx),
    y: _u(178),
    radius: _u(60),
    color: _rgba(255, 138, 91),
  );

  img.fillCircle(
    image,
    x: _u(mirror ? 906 : 118),
    y: _u(796),
    radius: _u(20),
    color: _rgba(156, 242, 213, 210),
  );

  img.fillCircle(
    image,
    x: _u(mirror ? 846 : 178),
    y: _u(868),
    radius: _u(11),
    color: _rgba(255, 177, 128, 230),
  );

  return image;
}

void _drawSymbol(img.Image image) {
  final shadow = _rgba(0, 26, 22);

  _roundedRect(
    image,
    x1: 256,
    y1: 262,
    x2: 768,
    y2: 836,
    radius: 122,
    color: _withAlpha(shadow, 24),
  );
  _roundedRect(
    image,
    x1: 262,
    y1: 254,
    x2: 762,
    y2: 822,
    radius: 116,
    color: _withAlpha(shadow, 34),
  );
  _roundedRect(
    image,
    x1: 268,
    y1: 246,
    x2: 756,
    y2: 808,
    radius: 111,
    color: _withAlpha(shadow, 44),
  );

  final coral = _rgba(255, 138, 91);
  _roundedRect(
    image,
    x1: 366,
    y1: 182,
    x2: 418,
    y2: 282,
    radius: 26,
    color: coral,
  );
  _roundedRect(
    image,
    x1: 606,
    y1: 182,
    x2: 658,
    y2: 282,
    radius: 26,
    color: coral,
  );

  _roundedRect(
    image,
    x1: 270,
    y1: 240,
    x2: 754,
    y2: 800,
    radius: 108,
    color: _rgba(255, 248, 234),
  );

  const rowCenters = <double>[354, 468, 582];
  final circleColors = <img.Color>[
    _rgba(0, 116, 99),
    _rgba(0, 139, 119),
    _rgba(255, 127, 85),
  ];
  const barWidths = <double>[254, 196, 228];
  const barAlphas = <int>[240, 190, 222];

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    img.fillCircle(
      image,
      x: _u(356),
      y: _u(cy),
      radius: _u(40),
      color: circleColors[i],
    );
    _drawCheckmark(image, 356, cy, _rgba(255, 248, 234));

    _roundedRect(
      image,
      x1: 422,
      y1: cy - 16,
      x2: 422 + barWidths[i],
      y2: cy + 16,
      radius: 16,
      color: _rgba(23, 63, 58, barAlphas[i]),
    );
  }

  _roundedRect(
    image,
    x1: 314,
    y1: 648,
    x2: 710,
    y2: 653,
    radius: 2.5,
    color: _rgba(228, 215, 195),
  );

  final deepTeal = _rgba(0, 126, 108);
  final mint = _rgba(156, 242, 213);
  final dotY = 708.0;

  for (var i = 0; i < 7; i++) {
    final cx = 368.0 + i * 48;
    if (i < 5) {
      img.fillCircle(
        image,
        x: _u(cx),
        y: _u(dotY),
        radius: _u(14.5),
        color: deepTeal,
      );
    } else if (i == 5) {
      img.fillCircle(
        image,
        x: _u(cx),
        y: _u(dotY),
        radius: _u(18),
        color: _rgba(255, 127, 85),
      );
      img.fillCircle(
        image,
        x: _u(cx),
        y: _u(dotY),
        radius: _u(5.5),
        color: _rgba(255, 248, 234),
      );
    } else {
      img.fillCircle(
        image,
        x: _u(cx),
        y: _u(dotY),
        radius: _u(16),
        color: _withAlpha(coral, 220),
      );
      img.fillCircle(
        image,
        x: _u(cx),
        y: _u(dotY),
        radius: _u(9.5),
        color: _rgba(255, 248, 234),
      );
    }
  }

  img.fillCircle(
    image,
    x: _u(716),
    y: _u(304),
    radius: _u(9),
    color: _withAlpha(mint, 255),
  );
}

void _drawCheckmark(img.Image image, double cx, double cy, img.Color color) {
  const start = _Point(-18, 1);
  const joint = _Point(-6, 13);
  const end = _Point(19, -13);
  const thickness = 16.0;
  const capRadius = thickness / 2;

  img.drawLine(
    image,
    x1: _u(cx + start.x),
    y1: _u(cy + start.y),
    x2: _u(cx + joint.x),
    y2: _u(cy + joint.y),
    color: color,
    thickness: _u(thickness),
  );
  img.drawLine(
    image,
    x1: _u(cx + joint.x),
    y1: _u(cy + joint.y),
    x2: _u(cx + end.x),
    y2: _u(cy + end.y),
    color: color,
    thickness: _u(thickness),
  );

  for (final point in const [start, joint, end]) {
    img.fillCircle(
      image,
      x: _u(cx + point.x),
      y: _u(cy + point.y),
      radius: _u(capRadius),
      color: color,
    );
  }
}

void _roundedRect(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: _u(x1),
    y1: _u(y1),
    x2: _u(x2),
    y2: _u(y2),
    radius: _u(radius),
    color: color,
  );
}

img.Color _withAlpha(img.Color color, int alpha) =>
    img.ColorRgba8(color.r.toInt(), color.g.toInt(), color.b.toInt(), alpha);

img.Image _downsample(img.Image source) => img.copyResize(
      source,
      width: _outputSize,
      height: _outputSize,
      interpolation: img.Interpolation.average,
    );

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;

  static _Rgb lerp(_Rgb a, _Rgb b, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return _Rgb(
      (a.r + (b.r - a.r) * clamped).round().clamp(0, 255),
      (a.g + (b.g - a.g) * clamped).round().clamp(0, 255),
      (a.b + (b.b - a.b) * clamped).round().clamp(0, 255),
    );
  }
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}
