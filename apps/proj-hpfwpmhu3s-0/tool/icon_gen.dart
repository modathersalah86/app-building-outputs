import 'dart:io';

import 'package:image/image.dart' as img;

final img.Color _paper = img.ColorRgb8(0xFA, 0xF9, 0xF7);
final img.Color _ink = img.ColorRgb8(0x1F, 0x1E, 0x1B);
final img.Color _accent = img.ColorRgb8(0x3E, 0x6B, 0x62);
final img.Color _check = img.ColorRgb8(0xFF, 0xFF, 0xFF);

void main(List<String> args) {
  // args[0] = display name, args[1] = design style. Both are accepted so the
  // output is deterministic for a given app; the geometry is hand-tuned for
  // "مهامي" (calm task list: one completed row, one pending row).
  final String name = args.isNotEmpty ? args[0] : 'مهامي';
  final String style = args.length > 1 ? args[1] : 'minimal';
  stdout.writeln('icon_gen: name="$name" style="$style"');

  Directory('assets/icon').createSync(recursive: true);

  final img.Image full = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fillRect(full, x1: 0, y1: 0, x2: 1023, y2: 1023, color: _paper);
  _drawGlyph(full, cx: 504, cy: 512, scale: 1.16);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(full));

  // Adaptive foreground: transparent canvas, paper tile and glyph kept inside
  // the central 66% safe zone (676 px of 1024).
  final img.Image fg = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fillRect(
    fg,
    x1: 176,
    y1: 176,
    x2: 848,
    y2: 848,
    radius: 112,
    color: _paper,
  );
  _drawGlyph(fg, cx: 504, cy: 512, scale: 0.86);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(fg));

  stdout.writeln('icon_gen: wrote assets/icon/app_icon.png');
  stdout.writeln('icon_gen: wrote assets/icon/app_icon_foreground.png');
}

/// Draws a two-row task-list symbol at [cx], [cy] scaled by [scale].
/// Row 1 (top) is completed: accent-filled circle with a white check.
/// Row 2 (bottom) is pending: ink ring with a rounded ink bar to its start
/// (right-hand side, matching the RTL layout of the app).
void _drawGlyph(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double scale,
}) {
  final double s = scale;
  final double rowRadius = 94 * s;
  final double checkX = cx + 150 * s;
  final double topY = cy - 118 * s;
  final double bottomY = cy + 118 * s;

  // Row 1 — completed task: filled accent circle with a white check mark.
  img.fillCircle(
    canvas,
    x: checkX.round(),
    y: topY.round(),
    radius: rowRadius.round(),
    color: _accent,
    antialias: true,
  );
  final double checkStroke = 34 * s;
  final List<List<double>> checkPoints = <List<double>>[
    <double>[checkX - 40 * s, topY + 2 * s],
    <double>[checkX - 8 * s, topY + 35 * s],
    <double>[checkX + 47 * s, topY - 33 * s],
  ];
  _roundedStroke(
    canvas,
    checkPoints[0][0],
    checkPoints[0][1],
    checkPoints[1][0],
    checkPoints[1][1],
    checkStroke,
    _check,
  );
  _roundedStroke(
    canvas,
    checkPoints[1][0],
    checkPoints[1][1],
    checkPoints[2][0],
    checkPoints[2][1],
    checkStroke,
    _check,
  );

  // Row 2 — pending task: ink ring with its interior cleared to paper.
  final double ringStroke = 30 * s;
  img.fillCircle(
    canvas,
    x: checkX.round(),
    y: bottomY.round(),
    radius: rowRadius.round(),
    color: _ink,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: checkX.round(),
    y: bottomY.round(),
    radius: (rowRadius - ringStroke).round(),
    color: _paper,
    antialias: true,
  );

  // Task line, placed on the start side (right in RTL) next to the circle.
  final double barRight = checkX - rowRadius - 52 * s;
  final double barLeft = cx - 206 * s;
  _roundedStroke(
    canvas,
    barLeft,
    bottomY,
    barRight,
    bottomY,
    44 * s,
    _ink,
  );
}

/// Draws a round-capped line segment of the given [width] in [color].
void _roundedStroke(
  img.Image canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double width,
  img.Color color,
) {
  img.drawLine(
    canvas,
    x1: x1.round(),
    y1: y1.round(),
    x2: x2.round(),
    y2: y2.round(),
    color: color,
    thickness: width,
    antialias: true,
  );
  final int radius = (width / 2).round();
  img.fillCircle(
    canvas,
    x: x1.round(),
    y: y1.round(),
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: x2.round(),
    y: y2.round(),
    radius: radius,
    color: color,
    antialias: true,
  );
}
