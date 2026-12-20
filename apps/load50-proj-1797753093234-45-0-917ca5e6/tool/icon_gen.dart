import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

const _Rgb _indigoTop = _Rgb(0x37, 0x42, 0xBD);
const _Rgb _indigoBottom = _Rgb(0x5B, 0x4B, 0xE2);
const _Rgb _indigoSoft = _Rgb(0x65, 0x6D, 0xEE);
const _Rgb _indigoDeep = _Rgb(0x2D, 0x36, 0x9F);
const _Rgb _card = _Rgb(0xF8, 0xF8, 0xFF);
const _Rgb _ink = _Rgb(0x25, 0x2B, 0x6B);
const _Rgb _muted = _Rgb(0xBC, 0xC1, 0xEA);
const _Rgb _track = _Rgb(0xDC, 0xE0, 0xFA);
const _Rgb _emerald = _Rgb(0x1F, 0x9D, 0x6B);
const _Rgb _amber = _Rgb(0xFF, 0xB8, 0x4D);
const _Rgb _coral = _Rgb(0xFF, 0x8A, 0x65);
const _Rgb _white = _Rgb(0xFF, 0xFF, 0xFF);

int _stableHash(String value) {
  var hash = 2166136261;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

_Rgb _lerp(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

img.ColorRgba8 _rgba(_Rgb color, [int alpha = 255]) {
  return img.ColorRgba8(color.r, color.g, color.b, alpha);
}

void _fillGradient(img.Image canvas, _Rgb top, _Rgb bottom) {
  for (var y = 0; y < canvas.height; y++) {
    final t = y / (canvas.height - 1);
    final color = _lerp(top, bottom, t);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: canvas.width - 1,
      y2: y,
      color: _rgba(color),
    );
  }
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final dx = bx - ax;
  final dy = by - ay;
  final lengthSquared = dx * dx + dy * dy;
  var t = lengthSquared == 0
      ? 0.0
      : ((px - ax) * dx + (py - ay) * dy) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final cx = ax + t * dx;
  final cy = ay + t * dy;
  return math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
}

void _blendPixel(
  img.Image canvas,
  int x,
  int y,
  _Rgb color,
  double coverage,
) {
  if (x < 0 || y < 0 || x >= canvas.width || y >= canvas.height) {
    return;
  }
  final alpha = coverage.clamp(0.0, 1.0);
  if (alpha <= 0) {
    return;
  }
  final pixel = canvas.getPixel(x, y);
  final r = (pixel.r * (1 - alpha) + color.r * alpha).round();
  final g = (pixel.g * (1 - alpha) + color.g * alpha).round();
  final b = (pixel.b * (1 - alpha) + color.b * alpha).round();
  final a = (pixel.a * (1 - alpha) + 255 * alpha).round();
  canvas.setPixelRgba(x, y, r, g, b, a);
}

void _drawCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required double scale,
  required _Rgb color,
}) {
  int scaled(num value) => (value * scale).round();

  final x1 = cx - scaled(24);
  final y1 = cy + scaled(2);
  final x2 = cx - scaled(7);
  final y2 = cy + scaled(19);
  final x3 = cx + scaled(27);
  final y3 = cy - scaled(20);
  final halfThickness = 10 * scale;

  final minX = math.min(x1, math.min(x2, x3)) - halfThickness.ceil() - 2;
  final maxX = math.max(x1, math.max(x2, x3)) + halfThickness.ceil() + 2;
  final minY = math.min(y1, math.min(y2, y3)) - halfThickness.ceil() - 2;
  final maxY = math.max(y1, math.max(y2, y3)) + halfThickness.ceil() + 2;

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final first = _distanceToSegment(
        x.toDouble(),
        y.toDouble(),
        x1.toDouble(),
        y1.toDouble(),
        x2.toDouble(),
        y2.toDouble(),
      );
      final second = _distanceToSegment(
        x.toDouble(),
        y.toDouble(),
        x2.toDouble(),
        y2.toDouble(),
        x3.toDouble(),
        y3.toDouble(),
      );
      final distance = math.min(first, second);
      final coverage = (halfThickness + 0.6 - distance).clamp(0.0, 1.0);
      _blendPixel(canvas, x, y, color, coverage);
    }
  }
}

void _drawChecklist(
  img.Image canvas, {
  required double scale,
  required double cornerRadius,
  required double progressFraction,
  required _Rgb accent,
  required int shadowAlpha,
}) {
  int tx(num x) => (512 + (x - 512) * scale).round();
  int ty(num y) => (512 + (y - 512) * scale).round();
  int tl(num length) => (length * scale).round();

  final left = tx(222);
  final top = ty(190);
  final right = tx(802);
  final bottom = ty(834);
  final radius = tl(cornerRadius);
  final shadowOffset = tl(28);

  img.fillRect(
    canvas,
    x1: left,
    y1: top + shadowOffset,
    x2: right,
    y2: bottom + shadowOffset,
    color: _rgba(_indigoDeep, shadowAlpha),
    radius: radius,
  );

  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    color: _rgba(_card),
    radius: radius,
  );

  final trackLeft = tx(312);
  final trackRight = tx(712);
  final trackTop = ty(268);
  final trackBottom = ty(304);
  img.fillRect(
    canvas,
    x1: trackLeft,
    y1: trackTop,
    x2: trackRight,
    y2: trackBottom,
    color: _rgba(_track),
    radius: tl(18),
  );
  img.fillRect(
    canvas,
    x1: trackLeft,
    y1: trackTop,
    x2: tx(312 + 400 * progressFraction),
    y2: trackBottom,
    color: _rgba(accent),
    radius: tl(18),
  );

  final rows = <({int centerY, bool checked, int barWidth, _Rgb barColor})>[
    (centerY: 432, checked: true, barWidth: 244, barColor: _ink),
    (centerY: 572, checked: true, barWidth: 184, barColor: _ink),
    (centerY: 712, checked: false, barWidth: 214, barColor: _muted),
  ];

  for (final row in rows) {
    final cx = tx(352);
    final cy = ty(row.centerY);
    if (row.checked) {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: tl(52),
        color: _rgba(_emerald),
        antialias: true,
      );
      _drawCheck(canvas, cx: cx, cy: cy, scale: scale, color: _white);
    } else {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: tl(52),
        color: _rgba(_indigoBottom),
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: tl(33),
        color: _rgba(_card),
        antialias: true,
      );
    }

    img.fillRect(
      canvas,
      x1: tx(448),
      y1: ty(row.centerY - 18),
      x2: tx(448 + row.barWidth),
      y2: ty(row.centerY + 18),
      color: _rgba(row.barColor),
      radius: tl(18),
    );
  }
}

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load 45-0';
  final style = args.length > 1 ? args[1] : 'modern';
  final styleKey = style.trim().toLowerCase();
  final expressive =
      !(styleKey.contains('classic') || styleKey.contains('minimal'));
  final seed = _stableHash('$displayName|$styleKey');

  final cornerRadius = expressive ? 122.0 : 98.0;
  final accent = expressive ? _amber : _coral;
  final progressFraction = 0.56 + ((seed >> 6) % 5) * 0.03;

  final full = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  _fillGradient(full, _indigoTop, _indigoBottom);
  img.fillCircle(
    full,
    x: 862 + (seed % 44),
    y: 118 + ((seed >> 4) % 40),
    radius: 264 + (seed % 5) * 10,
    color: _rgba(_indigoSoft),
    antialias: true,
  );
  img.fillCircle(
    full,
    x: 92 + ((seed >> 2) % 52),
    y: 918 - ((seed >> 5) % 32),
    radius: 300 + ((seed >> 8) % 4) * 12,
    color: _rgba(_indigoDeep),
    antialias: true,
  );
  _drawChecklist(
    full,
    scale: 1.0,
    cornerRadius: cornerRadius,
    progressFraction: progressFraction,
    accent: accent,
    shadowAlpha: 96,
  );

  final foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(
    foreground,
    scale: 0.73,
    cornerRadius: cornerRadius,
    progressFraction: progressFraction,
    accent: accent,
    shadowAlpha: 72,
  );

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated ${displayName} (${expressive ? 'expressive' : 'classic'}) icon in ${outputDir.path}',
  );
}
