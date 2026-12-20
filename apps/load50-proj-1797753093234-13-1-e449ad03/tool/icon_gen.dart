import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundLight,
    required this.backgroundDark,
    required this.ring,
    required this.card,
    required this.accent,
    required this.barStrong,
    required this.barSoft,
    required this.ringSoft,
    required this.shadow,
  });

  final img.Color background;
  final img.Color backgroundLight;
  final img.Color backgroundDark;
  final img.Color ring;
  final img.Color card;
  final img.Color accent;
  final img.Color barStrong;
  final img.Color barSoft;
  final img.Color ringSoft;
  final img.Color shadow;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: img.ColorRgba8(61, 95, 74, 255),
    backgroundLight: img.ColorRgba8(76, 114, 90, 255),
    backgroundDark: img.ColorRgba8(50, 82, 63, 255),
    ring: img.ColorRgba8(148, 183, 156, 255),
    card: img.ColorRgba8(248, 245, 237, 255),
    accent: img.ColorRgba8(61, 95, 74, 255),
    barStrong: img.ColorRgba8(192, 208, 194, 255),
    barSoft: img.ColorRgba8(214, 223, 215, 255),
    ringSoft: img.ColorRgba8(178, 193, 181, 255),
    shadow: img.ColorRgba8(18, 36, 26, 70),
  ),
  _Palette(
    background: img.ColorRgba8(47, 92, 98, 255),
    backgroundLight: img.ColorRgba8(62, 114, 120, 255),
    backgroundDark: img.ColorRgba8(38, 78, 84, 255),
    ring: img.ColorRgba8(146, 189, 193, 255),
    card: img.ColorRgba8(246, 245, 238, 255),
    accent: img.ColorRgba8(47, 92, 98, 255),
    barStrong: img.ColorRgba8(190, 210, 212, 255),
    barSoft: img.ColorRgba8(213, 224, 225, 255),
    ringSoft: img.ColorRgba8(176, 197, 200, 255),
    shadow: img.ColorRgba8(12, 32, 36, 70),
  ),
  _Palette(
    background: img.ColorRgba8(70, 88, 56, 255),
    backgroundLight: img.ColorRgba8(88, 108, 70, 255),
    backgroundDark: img.ColorRgba8(58, 75, 46, 255),
    ring: img.ColorRgba8(166, 186, 146, 255),
    card: img.ColorRgba8(248, 246, 236, 255),
    accent: img.ColorRgba8(70, 88, 56, 255),
    barStrong: img.ColorRgba8(202, 214, 186, 255),
    barSoft: img.ColorRgba8(220, 227, 208, 255),
    ringSoft: img.ColorRgba8(187, 200, 172, 255),
    shadow: img.ColorRgba8(24, 34, 16, 70),
  ),
];

_Palette _paletteFor(String name, String style) {
  final String lowerStyle = style.toLowerCase();
  if (lowerStyle.contains('modern') || lowerStyle.contains('material')) {
    return _palettes[0];
  }
  if (lowerStyle.contains('teal') || lowerStyle.contains('cool')) {
    return _palettes[1];
  }
  if (lowerStyle.contains('forest') || lowerStyle.contains('earthy')) {
    return _palettes[2];
  }
  int checksum = 0;
  for (final int unit in name.codeUnits) {
    checksum = (checksum + unit) % 9973;
  }
  return _palettes[checksum % _palettes.length];
}

void _drawChecklist(
  img.Image image,
  _Palette palette, {
  required int centerX,
  required int centerY,
  required double scale,
  required bool withShadow,
}) {
  final int cardWidth = (520 * scale).round();
  final int cardHeight = (560 * scale).round();
  final int cardX = centerX - cardWidth ~/ 2;
  final int cardY = centerY - cardHeight ~/ 2;
  final int corner = (84 * scale).round();

  if (withShadow) {
    final int offset = (20 * scale).round();
    img.fillRect(
      image,
      x1: cardX,
      y1: cardY + offset,
      x2: cardX + cardWidth - 1,
      y2: cardY + cardHeight - 1 + offset,
      radius: corner,
      color: palette.shadow,
    );
  }

  img.fillRect(
    image,
    x1: cardX,
    y1: cardY,
    x2: cardX + cardWidth - 1,
    y2: cardY + cardHeight - 1,
    radius: corner,
    color: palette.card,
  );

  final int circleX = cardX + (102 * scale).round();
  final int barLeft = cardX + (186 * scale).round();
  final int barRight = cardX + cardWidth - (78 * scale).round();
  final List<double> rowFractions = <double>[0.25, 0.5, 0.75];
  final int circleRadius = (46 * scale).round();
  final int stroke = (12 * scale).round().clamp(2, 60);

  for (int row = 0; row < rowFractions.length; row++) {
    final int rowY = cardY + (cardHeight * rowFractions[row]).round();
    final bool checked = row < 2;

    if (checked) {
      img.fillCircle(
        image,
        x: circleX,
        y: rowY,
        radius: circleRadius,
        color: palette.accent,
      );
      final int dx1 = (20 * scale).round();
      final int dy1 = (2 * scale).round();
      final int dx2 = (6 * scale).round();
      final int dy2 = (16 * scale).round();
      final int dx3 = (22 * scale).round();
      final int dy3 = (14 * scale).round();
      img.drawLine(
        image,
        x1: circleX - dx1,
        y1: rowY + dy1,
        x2: circleX - dx2,
        y2: rowY + dy2,
        color: palette.card,
        thickness: stroke,
        antialias: true,
      );
      img.drawLine(
        image,
        x1: circleX - dx2,
        y1: rowY + dy2,
        x2: circleX + dx3,
        y2: rowY - dy3,
        color: palette.card,
        thickness: stroke,
        antialias: true,
      );
      final int barHalf = (16 * scale).round();
      img.fillRect(
        image,
        x1: barLeft,
        y1: rowY - barHalf,
        x2: barRight,
        y2: rowY + barHalf,
        radius: barHalf,
        color: palette.barStrong,
      );
    } else {
      img.fillCircle(
        image,
        x: circleX,
        y: rowY,
        radius: circleRadius,
        color: palette.ringSoft,
      );
      img.fillCircle(
        image,
        x: circleX,
        y: rowY,
        radius: circleRadius - (12 * scale).round(),
        color: palette.card,
      );
      final int barHalf = (14 * scale).round();
      img.fillRect(
        image,
        x1: barLeft,
        y1: rowY - barHalf,
        x2: barRight - (112 * scale).round(),
        y2: rowY + barHalf,
        radius: barHalf,
        color: palette.barSoft,
      );
    }
  }
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 13-1';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image background = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 3,
  );
  img.fill(background, color: palette.background);

  img.fillCircle(
    background,
    x: 864,
    y: 156,
    radius: 300,
    color: palette.backgroundLight,
  );
  img.fillCircle(
    background,
    x: 136,
    y: 900,
    radius: 264,
    color: palette.backgroundDark,
  );

  img.fillCircle(
    background,
    x: 512,
    y: 512,
    radius: 348,
    color: palette.ring,
  );
  img.fillCircle(
    background,
    x: 512,
    y: 512,
    radius: 306,
    color: palette.background,
  );

  _drawChecklist(
    background,
    palette,
    centerX: 512,
    centerY: 520,
    scale: 1.0,
    withShadow: true,
  );

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _drawChecklist(
    foreground,
    palette,
    centerX: 512,
    centerY: 512,
    scale: 0.94,
    withShadow: false,
  );

  final Directory outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name ($style).');
}
