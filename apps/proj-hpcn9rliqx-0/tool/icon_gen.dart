import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _supersample = 2;
const int _canvasSize = _finalSize * _supersample;

class _Palette {
  const _Palette(this.background, this.light, this.waves);

  final int background;
  final int light;
  final List<int> waves;
}

const List<_Palette> _palettes = [
  _Palette(0xFF10252B, 0xFFF2EAD9, [0xFF4B8792, 0xFF33636E, 0xFF21454E]),
  _Palette(0xFF141F26, 0xFFF5EEDD, [0xFF56808B, 0xFF3C626C, 0xFF28464E]),
  _Palette(0xFF172329, 0xFFF1E8D6, [0xFF4E7F8A, 0xFF37616B, 0xFF254650]),
];

int _fnv1a(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _rgb(int argb, {int alpha = 255}) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    alpha,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Sea Poetry';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Minimal';

  final seed = _fnv1a('$name|$style');
  final palette = _palettes[seed % _palettes.length];
  final sunU = 0.64 + ((seed >> 8) % 5) * 0.02;

  final opaque = _renderSymbol(
    palette: palette,
    background: _rgb(palette.background),
    scale: 1.0,
    sunU: sunU,
  );
  final badge = _renderSymbol(
    palette: palette,
    background: _rgb(palette.background),
    scale: 0.65,
    sunU: sunU,
  );
  final foreground = _circularBadge(badge, radiusFraction: 0.327);

  final outDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in ${outDir.path}',
  );
}

img.Image _renderSymbol({
  required _Palette palette,
  required img.ColorRgba8 background,
  required double scale,
  required double sunU,
}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(canvas, color: background);

  final box = _canvasSize * scale;
  final originX = (_canvasSize - box) / 2.0;
  final originY = (_canvasSize - box) / 2.0;

  int xOf(double u) =>
      (originX + u * box).round().clamp(0, _canvasSize - 1);
  int yOf(double v) =>
      (originY + v * box).round().clamp(0, _canvasSize - 1);
  int len(num fraction) => math.max(1, (fraction * box).round());

  final light = _rgb(palette.light);

  // Calm sun or moon disc.
  img.fillCircle(
    canvas,
    x: xOf(sunU),
    y: yOf(0.255),
    radius: len(0.105),
    color: light,
    antialias: true,
  );

  // A single small sailboat resting on the water line.
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(xOf(0.395), yOf(0.305)),
      img.Point(xOf(0.395), yOf(0.605)),
      img.Point(xOf(0.535), yOf(0.605)),
    ],
    color: light,
  );
  img.drawLine(
    canvas,
    x1: xOf(0.395),
    y1: yOf(0.270),
    x2: xOf(0.395),
    y2: yOf(0.612),
    color: light,
    thickness: len(0.011),
  );
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(xOf(0.245), yOf(0.605)),
      img.Point(xOf(0.545), yOf(0.605)),
      img.Point(xOf(0.480), yOf(0.665)),
      img.Point(xOf(0.310), yOf(0.665)),
    ],
    color: light,
  );

  // Three flat layered wave bands, echoing the in-app seascape.
  const bases = [0.665, 0.750, 0.840];
  const amplitudes = [0.021, 0.026, 0.022];
  const frequencies = [1.35, 1.10, 1.55];
  const phases = [0.35, 2.10, 4.20];
  const steps = 140;
  for (var i = 0; i < 3; i++) {
    final vertices = <img.Point>[];
    for (var step = 0; step <= steps; step++) {
      final u = step / steps;
      final v = bases[i] +
          amplitudes[i] *
              math.sin(2 * math.pi * frequencies[i] * u + phases[i]);
      vertices.add(img.Point(xOf(u), yOf(v)));
    }
    vertices.add(img.Point(xOf(1.0), yOf(1.0)));
    vertices.add(img.Point(xOf(0.0), yOf(1.0)));
    img.fillPolygon(canvas, vertices: vertices, color: _rgb(palette.waves[i]));
  }

  return _downsample(canvas);
}

img.Image _circularBadge(img.Image scene, {required double radiusFraction}) {
  final out = img.Image(
    width: _finalSize,
    height: _finalSize,
    numChannels: 4,
  );
  img.fill(out, color: img.ColorRgba8(0, 0, 0, 0));
  final center = _finalSize / 2.0;
  final radius = _finalSize * radiusFraction;
  for (var y = 0; y < _finalSize; y++) {
    for (var x = 0; x < _finalSize; x++) {
      final dx = x + 0.5 - center;
      final dy = y + 0.5 - center;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = (radius - distance + 0.5).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      final p = scene.getPixel(x, y);
      out.setPixelRgba(
        x,
        y,
        p.r.round().clamp(0, 255),
        p.g.round().clamp(0, 255),
        p.b.round().clamp(0, 255),
        (coverage * 255).round().clamp(0, 255),
      );
    }
  }
  return out;
}

img.Image _downsample(img.Image source) {
  final out = img.Image(
    width: _finalSize,
    height: _finalSize,
    numChannels: 4,
  );
  final samples = _supersample * _supersample;
  for (var y = 0; y < _finalSize; y++) {
    for (var x = 0; x < _finalSize; x++) {
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      var a = 0.0;
      for (var dy = 0; dy < _supersample; dy++) {
        for (var dx = 0; dx < _supersample; dx++) {
          final p = source.getPixel(
            x * _supersample + dx,
            y * _supersample + dy,
          );
          final alpha = p.a / 255.0;
          r += p.r * alpha;
          g += p.g * alpha;
          b += p.b * alpha;
          a += alpha;
        }
      }
      if (a <= 0) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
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
