import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 4';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image icon = _render(palette, withBackground: true);
  final img.Image foreground = _render(palette, withBackground: false);

  final Directory directory = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));
  stdout.writeln('Wrote assets/icon/app_icon.png');
  stdout.writeln('Wrote assets/icon/app_icon_foreground.png');
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  const int size = 1024;
  const double center = size / 2;
  const double theta = -6 * math.pi / 180;
  final double cosTheta = math.cos(theta);
  final double sinTheta = math.sin(theta);

  final img.Image image = img.Image(
    width: size,
    height: size,
    numChannels: 4,
  );

  for (int y = 0; y < size; y += 1) {
    for (int x = 0; x < size; x += 1) {
      final double px = x + 0.5;
      final double py = y + 0.5;

      if (withBackground) {
        final double t = ((px * 0.55 + py * 0.45) / size).clamp(0.0, 1.0);
        final _Rgb background =
            _lerp(palette.backgroundTop, palette.backgroundBottom, t);
        image.setPixelRgba(x, y, background.r, background.g, background.b, 255);
        _blend(
          image,
          x,
          y,
          palette.ink,
          _radial(px, py, size * 0.22, size * 0.16, size * 0.62) * 0.16,
        );
        _blend(
          image,
          x,
          y,
          palette.accent,
          _radial(px, py, size * 0.84, size * 0.88, size * 0.52) * 0.12,
        );
      }

      final double dx = px - center;
      final double dy = py - center;
      final double lx = dx * cosTheta + dy * sinTheta;
      final double ly = -dx * sinTheta + dy * cosTheta;

      if (withBackground) {
        final double shadowDistance =
            _roundedRectSdf(lx, ly - 18, 216, 256, 68);
        _blend(
          image,
          x,
          y,
          const _Rgb(0, 24, 24),
          _softShadow(shadowDistance, 42) * 0.3,
        );
      }

      final double outerDistance = _roundedRectSdf(lx, ly, 210, 250, 64);
      _blend(image, x, y, palette.ink, _coverage(outerDistance));

      final double innerDistance = _roundedRectSdf(lx, ly, 198, 238, 54);
      _blend(image, x, y, palette.card, _coverage(innerDistance));

      for (int row = 0; row < 4; row += 1) {
        final double rowY = -150 + row * 90.0;
        final bool done = row < 2;
        final double circleDistance = _length(lx + 120, ly - rowY) - 22;

        if (done) {
          _blend(image, x, y, palette.ink, _coverage(circleDistance));
          final double firstCheck = _segmentDistance(
            lx,
            ly,
            -131,
            rowY,
            -122,
            rowY + 9,
          );
          final double secondCheck = _segmentDistance(
            lx,
            ly,
            -122,
            rowY + 9,
            -108,
            rowY - 10,
          );
          final double checkDistance = math.min(firstCheck, secondCheck) - 4;
          _blend(image, x, y, palette.card, _coverage(checkDistance));
        } else {
          final double ringDistance = (circleDistance.abs() - 4.5);
          _blend(
            image,
            x,
            y,
            palette.ink,
            _coverage(ringDistance) * 0.58,
          );
        }

        final double barEnd = <double>[122, 92, 138, 108][row];
        final double barDistance =
            _segmentDistance(lx, ly, -62, rowY, barEnd, rowY) - 8;
        _blend(
          image,
          x,
          y,
          palette.ink,
          _coverage(barDistance) * (done ? 0.9 : 0.46),
        );
      }
    }
  }

  return image;
}

void _blend(img.Image image, int x, int y, _Rgb color, double coverage) {
  final double sourceAlpha = coverage.clamp(0.0, 1.0);
  if (sourceAlpha <= 0) {
    return;
  }
  final img.Pixel pixel = image.getPixel(x, y);
  final double destinationAlpha = pixel.a.toDouble() / 255.0;
  final double outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
  if (outAlpha <= 0) {
    image.setPixelRgba(x, y, 0, 0, 0, 0);
    return;
  }
  final double destinationRed = pixel.r.toDouble();
  final double destinationGreen = pixel.g.toDouble();
  final double destinationBlue = pixel.b.toDouble();
  final double outRed = (color.r * sourceAlpha +
          destinationRed * destinationAlpha * (1 - sourceAlpha)) /
      outAlpha;
  final double outGreen = (color.g * sourceAlpha +
          destinationGreen * destinationAlpha * (1 - sourceAlpha)) /
      outAlpha;
  final double outBlue = (color.b * sourceAlpha +
          destinationBlue * destinationAlpha * (1 - sourceAlpha)) /
      outAlpha;
  image.setPixelRgba(
    x,
    y,
    outRed.round().clamp(0, 255),
    outGreen.round().clamp(0, 255),
    outBlue.round().clamp(0, 255),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

double _coverage(double signedDistance) =>
    (0.5 - signedDistance).clamp(0.0, 1.0);

double _softShadow(double signedDistance, double blur) {
  if (signedDistance <= 0) {
    return 1;
  }
  if (signedDistance >= blur) {
    return 0;
  }
  final double t = 1 - signedDistance / blur;
  return t * t * (3 - 2 * t);
}

double _roundedRectSdf(
  double x,
  double y,
  double halfWidth,
  double halfHeight,
  double radius,
) {
  final double qx = x.abs() - halfWidth + radius;
  final double qy = y.abs() - halfHeight + radius;
  final double outsideX = math.max(qx, 0);
  final double outsideY = math.max(qy, 0);
  final double inside = math.min(math.max(qx, qy), 0);
  return _length(outsideX, outsideY) + inside - radius;
}

double _segmentDistance(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double pax = px - ax;
  final double pay = py - ay;
  final double bax = bx - ax;
  final double bay = by - ay;
  final double denominator = bax * bax + bay * bay;
  final double h = denominator == 0
      ? 0
      : ((pax * bax + pay * bay) / denominator).clamp(0.0, 1.0);
  return _length(pax - bax * h, pay - bay * h);
}

double _radial(
  double px,
  double py,
  double cx,
  double cy,
  double radius,
) {
  final double distance = _length(px - cx, py - cy) / radius;
  if (distance >= 1) {
    return 0;
  }
  final double t = 1 - distance;
  return t * t * (3 - 2 * t);
}

double _length(double x, double y) => math.sqrt(x * x + y * y);

_Rgb _lerp(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

_Palette _paletteFor(String name, String style) {
  const _Palette teal = _Palette(
    backgroundTop: _Rgb(0, 88, 91),
    backgroundBottom: _Rgb(0, 132, 135),
    card: _Rgb(0, 57, 59),
    ink: _Rgb(232, 251, 244),
    accent: _Rgb(155, 231, 196),
  );
  const _Palette indigo = _Palette(
    backgroundTop: _Rgb(49, 54, 110),
    backgroundBottom: _Rgb(78, 92, 156),
    card: _Rgb(31, 34, 75),
    ink: _Rgb(240, 242, 255),
    accent: _Rgb(190, 198, 255),
  );
  const _Palette moss = _Palette(
    backgroundTop: _Rgb(49, 82, 52),
    backgroundBottom: _Rgb(79, 120, 74),
    card: _Rgb(31, 57, 34),
    ink: _Rgb(240, 252, 236),
    accent: _Rgb(190, 233, 166),
  );
  final String key = '${name.toLowerCase()}|${style.toLowerCase()}';
  final int hash = key.codeUnits.fold<int>(
    7,
    (int value, int unit) => (value * 31 + unit) & 0x7fffffff,
  );
  if (style.toLowerCase().contains('modern')) {
    return teal;
  }
  const List<_Palette> options = <_Palette>[teal, indigo, moss];
  return options[hash % options.length];
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.card,
    required this.ink,
    required this.accent,
  });

  final _Rgb backgroundTop;
  final _Rgb backgroundBottom;
  final _Rgb card;
  final _Rgb ink;
  final _Rgb accent;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}
