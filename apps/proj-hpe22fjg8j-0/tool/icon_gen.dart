import 'dart:io';

import 'package:image/image.dart' as img;

const int _design = 1024;
const int _scale = 2;
const int _size = _design * _scale;

int _p(num value) => (value * _scale).round();

typedef _Rgb = (int, int, int);

class _Palette {
  const _Palette({
    required this.start,
    required this.end,
    required this.deep,
    required this.accent,
    required this.accent2,
  });

  final _Rgb start;
  final _Rgb end;
  final _Rgb deep;
  final _Rgb accent;
  final _Rgb accent2;
}

const List<_Palette> _palettes = [
  _Palette(
    start: (79, 70, 229),
    end: (124, 58, 237),
    deep: (49, 46, 129),
    accent: (13, 148, 136),
    accent2: (245, 158, 11),
  ),
  _Palette(
    start: (67, 56, 202),
    end: (14, 116, 144),
    deep: (30, 27, 75),
    accent: (217, 119, 6),
    accent2: (219, 39, 119),
  ),
  _Palette(
    start: (109, 40, 217),
    end: (157, 23, 77),
    deep: (59, 7, 100),
    accent: (13, 148, 136),
    accent2: (245, 158, 11),
  ),
];

img.Color _c(_Rgb rgb, [int alpha = 255]) =>
    img.ColorRgba8(rgb.$1, rgb.$2, rgb.$3, alpha);

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _buildBackground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  final denom = 2.0 * (_size - 1);

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = (x + y) / denom;
      final gx = (x - _size * 0.78) / _size;
      final gy = (y - _size * 0.16) / _size;
      final glow = (1.0 - (gx * gx + gy * gy) * 3.2).clamp(0.0, 1.0) * 0.16;

      var r = palette.start.$1 + (palette.end.$1 - palette.start.$1) * t;
      var g = palette.start.$2 + (palette.end.$2 - palette.start.$2) * t;
      var b = palette.start.$3 + (palette.end.$3 - palette.start.$3) * t;
      r += (255 - r) * glow;
      g += (255 - g) * glow;
      b += (255 - b) * glow;

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }

  img.fillCircle(
    image,
    x: _p(838),
    y: _p(128),
    radius: _p(322),
    color: img.ColorRgba8(255, 255, 255, 18),
  );
  img.fillCircle(
    image,
    x: _p(864),
    y: _p(828),
    radius: _p(214),
    color: _c(palette.accent, 28),
  );
  img.fillCircle(
    image,
    x: _p(118),
    y: _p(936),
    radius: _p(366),
    color: _c(palette.deep, 66),
  );
  return image;
}

void _diamond(img.Image canvas, num cx, num cy, num half, img.Color color) {
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(_p(cx), _p(cy - half)),
      img.Point(_p(cx + half), _p(cy)),
      img.Point(_p(cx), _p(cy + half)),
      img.Point(_p(cx - half), _p(cy)),
    ],
    color: color,
  );
}

void _bolt(img.Image canvas, img.Color color) {
  const points = <(num, num)>[
    (532, 266),
    (470, 338),
    (503, 338),
    (490, 370),
    (554, 304),
    (522, 304),
  ];
  img.fillPolygon(
    canvas,
    vertices: [
      for (final point in points) img.Point(_p(point.$1), _p(point.$2))
    ],
    color: color,
  );
}

void _sparkle(img.Image canvas, num cx, num cy, num radius, img.Color color) {
  final thin = radius * 0.26;
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(_p(cx), _p(cy - radius)),
      img.Point(_p(cx + thin), _p(cy)),
      img.Point(_p(cx), _p(cy + radius)),
      img.Point(_p(cx - thin), _p(cy)),
    ],
    color: color,
  );
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(_p(cx - radius), _p(cy)),
      img.Point(_p(cx), _p(cy + thin)),
      img.Point(_p(cx + radius), _p(cy)),
      img.Point(_p(cx), _p(cy - thin)),
    ],
    color: color,
  );
}

void _paintShadow(img.Image canvas) {
  final shadow = img.ColorRgba8(18, 15, 60, 82);
  const dy = 16.0;

  img.fillRect(
    canvas,
    x1: _p(292),
    y1: _p(462 + dy),
    x2: _p(732),
    y2: _p(664 + dy),
    radius: _p(96),
    color: shadow,
  );
  img.fillCircle(
    canvas,
    x: _p(352),
    y: _p(652 + dy),
    radius: _p(112),
    color: shadow,
  );
  img.fillCircle(
    canvas,
    x: _p(672),
    y: _p(652 + dy),
    radius: _p(112),
    color: shadow,
  );
  _diamond(canvas, 512, 320 + dy, 102, shadow);
}

void _paintSymbol(img.Image canvas, _Palette palette) {
  final white = img.ColorRgba8(255, 255, 255, 255);
  final deep = _c(palette.deep);
  final accent = _c(palette.accent);
  final accent2 = _c(palette.accent2);

  img.fillRect(
    canvas,
    x1: _p(292),
    y1: _p(462),
    x2: _p(732),
    y2: _p(664),
    radius: _p(96),
    color: white,
  );
  img.fillCircle(canvas, x: _p(352), y: _p(652), radius: _p(112), color: white);
  img.fillCircle(canvas, x: _p(672), y: _p(652), radius: _p(112), color: white);

  img.fillRect(
    canvas,
    x1: _p(354),
    y1: _p(574),
    x2: _p(462),
    y2: _p(602),
    radius: _p(10),
    color: deep,
  );
  img.fillRect(
    canvas,
    x1: _p(394),
    y1: _p(534),
    x2: _p(422),
    y2: _p(642),
    radius: _p(10),
    color: deep,
  );

  img.fillCircle(canvas, x: _p(632), y: _p(568), radius: _p(24), color: accent);
  img.fillCircle(canvas,
      x: _p(680), y: _p(610), radius: _p(24), color: accent2);

  _diamond(canvas, 512, 592, 22, deep);
  _diamond(canvas, 512, 592, 10, white);

  _diamond(canvas, 512, 320, 102, white);
  _diamond(canvas, 512, 320, 88, accent);
  _diamond(canvas, 512, 320, 74, deep);
  _bolt(canvas, white);

  _sparkle(canvas, 706, 274, 28, white);
  _sparkle(canvas, 334, 356, 19, accent2);
  _sparkle(canvas, 690, 392, 12, img.ColorRgba8(255, 255, 255, 200));
}

img.Image _downsample(img.Image source) {
  final out = img.Image(width: _design, height: _design, numChannels: 4);
  const samples = _scale * _scale;

  for (var y = 0; y < _design; y++) {
    for (var x = 0; x < _design; x++) {
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      var a = 0.0;
      for (var sy = 0; sy < _scale; sy++) {
        for (var sx = 0; sx < _scale; sx++) {
          final pixel = source.getPixel(x * _scale + sx, y * _scale + sy);
          final alpha = pixel.a / 255.0;
          r += pixel.r * alpha;
          g += pixel.g * alpha;
          b += pixel.b * alpha;
          a += alpha;
        }
      }
      if (a <= 0) {
        out.setPixelRgba(x, y, 255, 255, 255, 0);
      } else {
        out.setPixelRgba(
          x,
          y,
          (r / a).round().clamp(0, 255),
          (g / a).round().clamp(0, 255),
          (b / a).round().clamp(0, 255),
          (a / samples * 255).round().clamp(0, 255),
        );
      }
    }
  }
  return out;
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'GameTopUp Sudan';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern (Material 3)';

  final hash = _stableHash('$name|$style');
  final palette = _palettes[hash % _palettes.length];

  final full = _buildBackground(palette);
  _paintShadow(full);
  _paintSymbol(full, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _paintShadow(foreground);
  _paintSymbol(foreground, palette);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final iconFile = File('${directory.path}/app_icon.png');
  final foregroundFile = File('${directory.path}/app_icon_foreground.png');

  iconFile.writeAsBytesSync(img.encodePng(_downsample(full)));
  foregroundFile.writeAsBytesSync(img.encodePng(_downsample(foreground)));

  stdout.writeln(
    'Generated $name ($style) -> ${iconFile.path}, ${foregroundFile.path}',
  );
}
