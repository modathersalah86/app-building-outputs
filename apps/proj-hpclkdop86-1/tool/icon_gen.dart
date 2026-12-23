import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _workSize = _finalSize * 2;
const int _center = _workSize ~/ 2;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];
  final int seed = _stableHash('$name|$style');
  final int rayCount = 24 + (seed % 3) * 4;
  final double rayOffset = ((seed >> 8) % 360) * math.pi / 180;

  final img.Image background = img.Image(
    width: _workSize,
    height: _workSize,
    numChannels: 4,
  );
  _paintBackground(background, rayCount, rayOffset);
  _SymbolRenderer(background, _workSize / _finalSize).paint();
  final img.Image icon = img.copyResize(
    background,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  final img.Image foregroundWork = img.Image(
    width: _workSize,
    height: _workSize,
    numChannels: 4,
  );
  img.fill(foregroundWork, color: img.ColorRgba8(0, 0, 0, 0));
  _SymbolRenderer(foregroundWork, _workSize / _finalSize * 0.82).paint();
  final img.Image foreground = img.copyResize(
    foregroundWork,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  final File iconFile = File('${output.path}/app_icon.png')
    ..writeAsBytesSync(img.encodePng(icon));
  final File foregroundFile = File('${output.path}/app_icon_foreground.png')
    ..writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated ${iconFile.path} (${icon.width}x${icon.height})');
  stdout.writeln(
    'Generated ${foregroundFile.path} (${foreground.width}x${foreground.height})',
  );
}

int _stableHash(String input) {
  int hash = 0x811C9DC5;
  for (final int code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _rgba(int r, int g, int b, [int a = 255]) {
  return img.ColorRgba8(r, g, b, a);
}

void _paintBackground(img.Image image, int rayCount, double rayOffset) {
  const _Rgb top = _Rgb(21, 107, 86);
  const _Rgb bottom = _Rgb(4, 39, 32);
  const _Rgb glow = _Rgb(47, 148, 116);
  const _Rgb gold = _Rgb(242, 193, 78);
  final double n = _workSize.toDouble();

  for (int y = 0; y < _workSize; y++) {
    final double v = y / (n - 1);
    for (int x = 0; x < _workSize; x++) {
      final double u = x / (n - 1);
      double t = (1 - u) * 0.32 + v * 0.68;
      t = t < 0 ? 0 : (t > 1 ? 1 : t);
      double r = top.r + (bottom.r - top.r) * t;
      double g = top.g + (bottom.g - top.g) * t;
      double b = top.b + (bottom.b - top.b) * t;

      final double gx = u - 0.5;
      final double gy = v - 0.36;
      double glowAmount = 1 - (gx * gx + gy * gy) / 0.3;
      if (glowAmount > 0) {
        glowAmount = glowAmount * glowAmount * 0.38;
        r += (glow.r - r) * glowAmount;
        g += (glow.g - g) * glowAmount;
        b += (glow.b - b) * glowAmount;
      }

      final double cx = u - 0.5;
      final double cy = v - 0.5;
      double halo = 1 - (cx * cx + cy * cy) / 0.2;
      if (halo > 0) {
        halo = halo * halo * 0.1;
        r += (gold.r - r) * halo;
        g += (gold.g - g) * halo;
        b += (gold.b - b) * halo;
      }

      double vignette = cx * cx + cy * cy;
      vignette = vignette > 0.5 ? 0.5 : vignette;
      final double shade = vignette * 0.3;
      r *= 1 - shade;
      g *= 1 - shade;
      b *= 1 - shade;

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

  _ring(
    image,
    _center,
    _center,
    (_workSize / _finalSize * 470).round(),
    (_workSize / _finalSize * 1.6).round(),
    _rgba(255, 255, 255, 14),
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: (_workSize / _finalSize * 396).round(),
    color: _rgba(242, 193, 78, 18),
  );
  _ring(
    image,
    _center,
    _center,
    (_workSize / _finalSize * 418).round(),
    (_workSize / _finalSize * 3).round(),
    _rgba(255, 240, 200, 24),
  );

  for (int i = 0; i < rayCount; i++) {
    final double angle = rayOffset + (math.pi * 2 / rayCount) * i;
    final bool wide = i.isEven;
    final int thickness = wide ? 68 : 26;
    final int alpha = wide ? 10 : 7;
    final double dx = math.cos(angle);
    final double dy = math.sin(angle);
    img.drawLine(
      image,
      x1: (_center + dx * 820).round(),
      y1: (_center + dy * 820).round(),
      x2: (_center + dx * 1620).round(),
      y2: (_center + dy * 1620).round(),
      color: _rgba(242, 193, 78, alpha),
      thickness: thickness,
    );
  }
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

class _SymbolRenderer {
  _SymbolRenderer(this.image, this.k);

  final img.Image image;
  final double k;

  img.Point _p(num x, num y) {
    return img.Point(_center + (x - 512) * k, _center + (y - 512) * k);
  }

  int _x(num x) => (_center + (x - 512) * k).round();

  int _y(num y) => (_center + (y - 512) * k).round();

  int _len(num value) => (value * k).round();

  void paint() {
    _paintWreath();
    _paintShield();
    _paintStar();
  }

  void _paintWreath() {
    const double cx = 512;
    const double cy = 512;
    const double radius = 342;
    const double stemStart = 85 * math.pi / 180;
    const double stemEnd = -28 * math.pi / 180;
    const double leafStart = 80 * math.pi / 180;
    const double leafEnd = -24 * math.pi / 180;

    for (final int side in <int>[1, -1]) {
      const int stemSteps = 48;
      for (int i = 0; i < stemSteps; i++) {
        final double a0 = stemStart + (stemEnd - stemStart) * i / stemSteps;
        final double a1 =
            stemStart + (stemEnd - stemStart) * (i + 1) / stemSteps;
        final double x0 = cx + side * math.cos(a0) * radius;
        final double y0 = cy + math.sin(a0) * radius;
        final double x1 = cx + side * math.cos(a1) * radius;
        final double y1 = cy + math.sin(a1) * radius;
        img.drawLine(
          image,
          x1: _x(x0),
          y1: _y(y0),
          x2: _x(x1),
          y2: _y(y1),
          color: _rgba(194, 142, 47),
          thickness: _len(10),
        );
      }

      const int leafCount = 12;
      for (int i = 0; i < leafCount; i++) {
        final double angle =
            leafStart + (leafEnd - leafStart) * i / (leafCount - 1);
        final double px = cx + side * math.cos(angle) * radius;
        final double py = cy + math.sin(angle) * radius;
        final double tangentX = side * math.sin(angle);
        final double tangentY = -math.cos(angle);
        final double tangentAngle = math.atan2(tangentY, tangentX);
        final double leafAngle = tangentAngle + side * 0.72;
        final bool large = i.isEven;
        final double length = large ? 67 : 57;
        final double width = large ? 27 : 23;
        _drawLeaf(
          px,
          py,
          math.cos(leafAngle),
          math.sin(leafAngle),
          length,
          width,
          large ? _rgba(224, 176, 72) : _rgba(210, 160, 58),
        );
      }
    }

    img.fillCircle(
      image,
      x: _x(512),
      y: _y(854),
      radius: _len(21),
      color: _rgba(194, 142, 47),
    );
    img.fillCircle(
      image,
      x: _x(512),
      y: _y(853),
      radius: _len(12),
      color: _rgba(242, 193, 78),
    );
    img.fillCircle(
      image,
      x: _x(512),
      y: _y(852),
      radius: _len(4),
      color: _rgba(255, 238, 190),
    );
  }

  void _drawLeaf(
    double baseX,
    double baseY,
    double dx,
    double dy,
    double length,
    double width,
    img.Color color,
  ) {
    final double centerX = baseX + dx * length * 0.52;
    final double centerY = baseY + dy * length * 0.52;
    final double halfLength = length * 0.52;
    final double halfWidth = width * 0.5;
    final double normalX = -dy;
    final double normalY = dx;
    final List<img.Point> points = <img.Point>[];

    for (int i = 0; i <= 6; i++) {
      final double t = -1 + 2 * i / 6;
      final double profile = halfWidth * math.sqrt(math.max(0, 1 - t * t));
      points.add(
        _p(
          centerX + dx * halfLength * t + normalX * profile,
          centerY + dy * halfLength * t + normalY * profile,
        ),
      );
    }
    for (int i = 6; i >= 0; i--) {
      final double t = -1 + 2 * i / 6;
      final double profile = halfWidth * math.sqrt(math.max(0, 1 - t * t));
      points.add(
        _p(
          centerX + dx * halfLength * t - normalX * profile,
          centerY + dy * halfLength * t - normalY * profile,
        ),
      );
    }

    img.fillPolygon(image, vertices: points, color: color);
    img.drawLine(
      image,
      x1: _x(baseX + dx * length * 0.14),
      y1: _y(baseY + dy * length * 0.14),
      x2: _x(baseX + dx * length * 0.86),
      y2: _y(baseY + dy * length * 0.86),
      color: _rgba(252, 224, 148, 210),
      thickness: _len(2.2),
    );
  }

  void _paintShield() {
    img.fillPolygon(
      image,
      vertices: _shieldPoints(top: 270, halfWidth: 206, height: 476),
      color: _rgba(217, 164, 65),
    );
    img.fillPolygon(
      image,
      vertices: _shieldPoints(top: 286, halfWidth: 190, height: 446),
      color: _rgba(255, 244, 222),
    );
    img.fillPolygon(
      image,
      vertices: _shieldPoints(top: 310, halfWidth: 164, height: 398),
      color: _rgba(10, 64, 52),
    );

    _ring(
      image,
      _x(512),
      _y(512),
      _len(142),
      _len(6),
      _rgba(242, 193, 78, 150),
    );
  }

  List<img.Point> _shieldPoints({
    required double top,
    required double halfWidth,
    required double height,
  }) {
    const double cx = 512;
    final double bottom = top + height;
    final double midY = top + height * 0.5;
    final double corner = math.min(46, halfWidth * 0.26);
    final List<img.Point> points = <img.Point>[];

    points.add(_p(cx - halfWidth + corner, top));
    points.add(_p(cx + halfWidth - corner, top));
    _addQuad(
      points,
      cx + halfWidth - corner,
      top,
      cx + halfWidth,
      top,
      cx + halfWidth,
      top + corner,
    );
    points.add(_p(cx + halfWidth, midY));
    _addCubic(
      points,
      cx + halfWidth,
      midY,
      cx + halfWidth,
      top + height * 0.76,
      cx + halfWidth * 0.46,
      top + height * 0.93,
      cx,
      bottom,
    );
    _addCubic(
      points,
      cx,
      bottom,
      cx - halfWidth * 0.46,
      top + height * 0.93,
      cx - halfWidth,
      top + height * 0.76,
      cx - halfWidth,
      midY,
    );
    points.add(_p(cx - halfWidth, top + corner));
    _addQuad(
      points,
      cx - halfWidth,
      top + corner,
      cx - halfWidth,
      top,
      cx - halfWidth + corner,
      top,
    );
    return points;
  }

  void _addQuad(
    List<img.Point> out,
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
  ) {
    const int steps = 8;
    for (int i = 1; i <= steps; i++) {
      final double t = i / steps;
      final double u = 1 - t;
      final double x = u * u * x0 + 2 * u * t * x1 + t * t * x2;
      final double y = u * u * y0 + 2 * u * t * y1 + t * t * y2;
      out.add(_p(x, y));
    }
  }

  void _addCubic(
    List<img.Point> out,
    double x0,
    double y0,
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    const int steps = 18;
    for (int i = 1; i <= steps; i++) {
      final double t = i / steps;
      final double u = 1 - t;
      final double x =
          u * u * u * x0 +
          3 * u * u * t * x1 +
          3 * u * t * t * x2 +
          t * t * t * x3;
      final double y =
          u * u * u * y0 +
          3 * u * u * t * y1 +
          3 * u * t * t * y2 +
          t * t * t * y3;
      out.add(_p(x, y));
    }
  }

  void _paintStar() {
    img.fillPolygon(
      image,
      vertices: _starPoints(512, 520, 110, 47),
      color: _rgba(0, 0, 0, 60),
    );
    img.fillPolygon(
      image,
      vertices: _starPoints(512, 512, 108, 46),
      color: _rgba(245, 201, 90),
    );
    img.fillCircle(
      image,
      x: _x(512),
      y: _y(512),
      radius: _len(15),
      color: _rgba(255, 226, 140),
    );
  }

  List<img.Point> _starPoints(
    double cx,
    double cy,
    double outerRadius,
    double innerRadius,
  ) {
    final List<img.Point> points = <img.Point>[];
    for (int i = 0; i < 10; i++) {
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final double radius = i.isEven ? outerRadius : innerRadius;
      points.add(
        _p(cx + math.cos(angle) * radius, cy + math.sin(angle) * radius),
      );
    }
    return points;
  }
}

void _ring(
  img.Image image,
  int cx,
  int cy,
  int radius,
  int thickness,
  img.Color color,
) {
  for (int i = 0; i < thickness; i++) {
    img.drawCircle(image, x: cx, y: cy, radius: radius - i, color: color);
  }
}
