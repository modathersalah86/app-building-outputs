import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final displayName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 31';
  final style = args.length > 1 ? args[1].toLowerCase() : 'modern';

  final accent = _accentFor(displayName, style);
  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(icon, color: img.ColorRgba8(7, 59, 54, 255));

  img.fillCircle(
    icon,
    x: 154,
    y: 158,
    radius: 322,
    color: img.ColorRgba8(11, 77, 70, 255),
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 902,
    y: 916,
    radius: 362,
    color: img.ColorRgba8(14, 91, 82, 255),
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 882,
    y: 170,
    radius: 14,
    color: img.ColorRgba8(142, 214, 155, 110),
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 144,
    y: 864,
    radius: 20,
    color: img.ColorRgba8(142, 214, 155, 90),
    antialias: true,
  );

  _drawSymbol(icon, accent, shadowAlpha: 130);

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, accent, shadowAlpha: 80);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.PngEncoder().encode(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.PngEncoder().encode(foreground));

  stdout.writeln(
    'Generated habit checklist icon for "$displayName" (${style.isEmpty ? 'modern' : style}).',
  );
}

img.Color _accentFor(String displayName, String style) {
  if (style.contains('calm')) {
    return img.ColorRgba8(142, 214, 155, 255);
  }
  if (style.contains('bold') || style.contains('vibrant')) {
    return img.ColorRgba8(255, 138, 116, 255);
  }
  final seed = displayName.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
  final accents = <img.Color>[
    img.ColorRgba8(255, 183, 122, 255),
    img.ColorRgba8(142, 214, 155, 255),
    img.ColorRgba8(255, 138, 116, 255),
    img.ColorRgba8(199, 181, 255, 255),
  ];
  return accents[seed % accents.length];
}

void _drawSymbol(img.Image image, img.Color accent,
    {required int shadowAlpha}) {
  final card = img.ColorRgba8(246, 251, 248, 255);
  final ink = img.ColorRgba8(11, 77, 70, 255);
  final teal = img.ColorRgba8(10, 124, 108, 255);
  final quiet = img.ColorRgba8(197, 220, 214, 255);
  final ring = img.ColorRgba8(154, 189, 181, 255);

  img.fillRect(
    image,
    x1: 222,
    y1: 222,
    x2: 802,
    y2: 840,
    radius: 120,
    color: img.ColorRgba8(3, 30, 27, shadowAlpha),
  );
  img.fillCircle(
    image,
    x: 748,
    y: 270,
    radius: 88,
    color: accent,
    antialias: true,
  );
  img.fillRect(
    image,
    x1: 222,
    y1: 202,
    x2: 802,
    y2: 822,
    radius: 120,
    color: card,
  );

  img.fillRect(
    image,
    x1: 444,
    y1: 178,
    x2: 580,
    y2: 238,
    radius: 30,
    color: teal,
  );
  img.fillRect(
    image,
    x1: 478,
    y1: 194,
    x2: 546,
    y2: 218,
    radius: 12,
    color: img.ColorRgba8(159, 224, 211, 255),
  );

  const rowCenters = <int>[386, 520, 654];
  for (var index = 0; index < rowCenters.length; index += 1) {
    final y = rowCenters[index];
    final complete = index < 2;
    if (complete) {
      img.fillCircle(
        image,
        x: 342,
        y: y,
        radius: 46,
        color: teal,
        antialias: true,
      );
      _checkmark(image, 342, y, img.ColorRgba8(255, 255, 255, 255));
    } else {
      img.fillCircle(
        image,
        x: 342,
        y: y,
        radius: 45,
        color: ring,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 342,
        y: y,
        radius: 31,
        color: card,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: 418,
      y1: y - 13,
      x2: 712,
      y2: y + 13,
      radius: 13,
      color: complete ? ink : quiet,
    );
  }
}

void _checkmark(img.Image image, int x, int y, img.Color color) {
  img.drawLine(
    image,
    x1: x - 21,
    y1: y,
    x2: x - 5,
    y2: y + 16,
    color: color,
    thickness: 17,
    antialias: false,
  );
  img.drawLine(
    image,
    x1: x - 5,
    y1: y + 16,
    x2: x + 23,
    y2: y - 18,
    color: color,
    thickness: 17,
    antialias: false,
  );
}
