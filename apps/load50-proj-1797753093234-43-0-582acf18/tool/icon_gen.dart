import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 2048;

void main(List<String> args) {
  final displayName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 43-0';
  final rawStyle = args.length > 1 ? args[1].trim() : '';
  final styleLabel = rawStyle.isEmpty ? 'Modern (Material 3)' : rawStyle;

  Directory('assets/icon').createSync(recursive: true);

  final icon = _render(transparentBackground: false);
  final foreground = _render(transparentBackground: true);

  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  final shortStyle = styleLabel.length > 60
      ? '${styleLabel.substring(0, 60)}...'
      : styleLabel;
  stdout.writeln(
    'Generated 1024x1024 icons for "$displayName" ($shortStyle).',
  );
}

img.Image _render({required bool transparentBackground}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (!transparentBackground) {
    _paintBackground(canvas);
  }
  _paintSymbol(canvas);

  return img.copyResize(
    canvas,
    width: 1024,
    height: 1024,
    interpolation: img.Interpolation.cubic,
  );
}

void _paintBackground(img.Image canvas) {
  const top = [0x00, 0x3B, 0x2E];
  const bottom = [0x0C, 0x7C, 0x5D];
  final last = canvas.height - 1;

  for (var y = 0; y < canvas.height; y++) {
    final t = y / last;
    final color = img.ColorRgba8(
      _lerp(top[0], bottom[0], t),
      _lerp(top[1], bottom[1], t),
      _lerp(top[2], bottom[2], t),
      255,
    );
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: canvas.width - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    canvas,
    x: 1710,
    y: 300,
    radius: 560,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 240,
    y: 1820,
    radius: 620,
    color: img.ColorRgba8(120, 240, 200, 26),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 1820,
    y: 1840,
    radius: 460,
    color: img.ColorRgba8(255, 200, 87, 26),
    antialias: true,
  );
}

void _paintSymbol(img.Image canvas) {
  final cardColor = img.ColorRgba8(0xF4, 0xFB, 0xF7, 255);
  final shadowColor = img.ColorRgba8(0x00, 0x1A, 0x14, 90);
  final clipColor = img.ColorRgba8(0xFF, 0xC8, 0x57, 255);
  final slotColor = img.ColorRgba8(0x0B, 0x5C, 0x47, 150);
  final tealColor = img.ColorRgba8(0x0A, 0x78, 0x5C, 255);
  final inkColor = img.ColorRgba8(0x15, 0x3E, 0x35, 255);
  final amberColor = img.ColorRgba8(0xF2, 0xA9, 0x00, 255);
  final white = img.ColorRgba8(255, 255, 255, 255);

  img.fillRect(
    canvas,
    x1: 590,
    y1: 520,
    x2: 1490,
    y2: 1640,
    radius: 170,
    color: shadowColor,
  );

  img.fillRect(
    canvas,
    x1: 574,
    y1: 472,
    x2: 1474,
    y2: 1592,
    radius: 160,
    color: cardColor,
  );

  img.fillRect(
    canvas,
    x1: 892,
    y1: 382,
    x2: 1156,
    y2: 510,
    radius: 64,
    color: clipColor,
  );
  img.fillRect(
    canvas,
    x1: 950,
    y1: 428,
    x2: 1098,
    y2: 452,
    radius: 12,
    color: slotColor,
  );

  const rowCenters = [792, 1032, 1272];
  const lineEnds = [1330, 1330, 1218];

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    const cx = 790;

    if (i < 2) {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 74,
        color: tealColor,
        antialias: true,
      );
      _drawCheckMark(canvas, cx, cy, white);
    } else {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 74,
        color: amberColor,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 54,
        color: cardColor,
        antialias: true,
      );
    }

    img.fillRect(
      canvas,
      x1: 924,
      y1: cy - 28,
      x2: lineEnds[i],
      y2: cy + 28,
      radius: 28,
      color: inkColor,
    );
  }
}

void _drawCheckMark(img.Image canvas, int cx, int cy, img.Color color) {
  img.drawLine(
    canvas,
    x1: cx - 34,
    y1: cy + 2,
    x2: cx - 9,
    y2: cy + 27,
    color: color,
    thickness: 28,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: cx - 9,
    y1: cy + 27,
    x2: cx + 38,
    y2: cy - 28,
    color: color,
    thickness: 28,
    antialias: true,
  );
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();
