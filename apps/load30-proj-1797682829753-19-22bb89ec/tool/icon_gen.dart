import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

const List<int> _accents = <int>[
  0xE8875A,
  0xF2B544,
  0x7FB8E6,
  0xE58AA8,
];

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$displayName|$style');
  final img.Color accent = _rgb(_accents[seed % _accents.length]);

  final img.Image icon = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  _paintBackground(icon);
  _paintChecklist(
    icon,
    scale: 1.0,
    includeShadow: true,
    accent: accent,
  );

  final img.Image foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  _paintChecklist(
    foreground,
    scale: 0.8,
    includeShadow: false,
    accent: accent,
  );

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons for $displayName ($style).');
}

void _paintBackground(img.Image canvas) {
  const int topR = 0x0E, topG = 0x3B, topB = 0x33;
  const int bottomR = 0x2F, bottomG = 0x6F, bottomB = 0x5E;

  for (var y = 0; y < canvas.height; y++) {
    final double t = y / (canvas.height - 1);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: canvas.width - 1,
      y2: y,
      color: img.ColorRgb8(
        (topR + (bottomR - topR) * t).round(),
        (topG + (bottomG - topG) * t).round(),
        (topB + (bottomB - topB) * t).round(),
      ),
    );
  }

  img.fillCircle(
    canvas,
    x: 880,
    y: 150,
    radius: 300,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 120,
    y: 930,
    radius: 330,
    color: img.ColorRgba8(0, 0, 0, 26),
    antialias: true,
  );
}

void _paintChecklist(
  img.Image canvas, {
  required double scale,
  required bool includeShadow,
  required img.Color accent,
}) {
  const double cx = _canvasSize / 2;
  const double cy = _canvasSize / 2;

  double s(num value) => value * scale;

  final int half = s(300).round();
  final int cardRadius = s(120).round();
  final int left = (cx - half).round();
  final int top = (cy - half).round();
  final int right = (cx + half).round();
  final int bottom = (cy + half).round();

  final img.Color cream = _rgb(0xF7F4EA);
  final img.Color muted = _rgb(0xA9C4BA);
  final img.Color onAccent = _contrastOn(accent);

  if (includeShadow) {
    img.fillRect(
      canvas,
      x1: left,
      y1: top + s(16).round(),
      x2: right,
      y2: bottom + s(16).round(),
      radius: cardRadius,
      color: img.ColorRgba8(0, 0, 0, 46),
    );
  }

  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: cardRadius,
    color: cream,
  );

  for (var row = 0; row < 3; row++) {
    final bool completed = row == 0;
    final int rowY = (cy + s(-150 + row * 150)).round();
    final int circleX = (cx + s(-160)).round();
    final int radius = s(44).round();

    if (completed) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: radius,
        color: accent,
        antialias: true,
      );
      _paintCheckMark(
        canvas,
        centerX: circleX.toDouble(),
        centerY: rowY.toDouble(),
        scale: scale,
        color: onAccent,
      );
    } else {
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: radius,
        color: muted,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: radius - s(13).round(),
        color: cream,
        antialias: true,
      );
    }

    final img.Color lineColor = completed ? accent : muted;
    final int lineStartX = (cx + s(-88)).round();
    final int lineEndX = (cx + s(160)).round();
    final num thickness = s(30);
    final int capRadius = (thickness / 2).round();

    img.drawLine(
      canvas,
      x1: lineStartX,
      y1: rowY,
      x2: lineEndX,
      y2: rowY,
      color: lineColor,
      thickness: thickness,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: lineStartX,
      y: rowY,
      radius: capRadius,
      color: lineColor,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: lineEndX,
      y: rowY,
      radius: capRadius,
      color: lineColor,
      antialias: true,
    );
  }
}

void _paintCheckMark(
  img.Image canvas, {
  required double centerX,
  required double centerY,
  required double scale,
  required img.Color color,
}) {
  final double thickness = 11 * scale;

  double px(double value) => centerX + value * scale;
  double py(double value) => centerY + value * scale;

  final double p1x = px(-19), p1y = py(0);
  final double p2x = px(-4), p2y = py(15);
  final double p3x = px(22), p3y = py(-15);

  void segment(double x1, double y1, double x2, double y2) {
    img.drawLine(
      canvas,
      x1: x1.round(),
      y1: y1.round(),
      x2: x2.round(),
      y2: y2.round(),
      color: color,
      thickness: thickness,
      antialias: true,
    );
  }

  segment(p1x, p1y, p2x, p2y);
  segment(p2x, p2y, p3x, p3y);

  final int cap = (thickness / 2).round();
  for (final List<double> point in <List<double>>[
    <double>[p1x, p1y],
    <double>[p2x, p2y],
    <double>[p3x, p3y],
  ]) {
    img.fillCircle(
      canvas,
      x: point[0].round(),
      y: point[1].round(),
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

img.Color _rgb(int hex) => img.ColorRgb8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
    );

img.Color _contrastOn(img.Color color) {
  final double luminance =
      (0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b) / 255;
  return luminance > 0.55 ? _rgb(0x102A24) : _rgb(0xFFFFFF);
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}
