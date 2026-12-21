import 'dart:io';
import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.accent,
    required this.card,
    required this.bar,
  });

  final int background;
  final int accent;
  final int card;
  final int bar;
}

const _Palette _modern = _Palette(
  background: 0xFF2F6F5E,
  accent: 0xFF7FD8BE,
  card: 0xFFF3FBF6,
  bar: 0xFF9DBDB0,
);

const _Palette _vibrant = _Palette(
  background: 0xFF4353A8,
  accent: 0xFFFFC46B,
  card: 0xFFF7F6FF,
  bar: 0xFFAEB6DF,
);

const _Palette _warm = _Palette(
  background: 0xFF8C4A2F,
  accent: 0xFFFFD08A,
  card: 0xFFFDF6EE,
  bar: 0xFFD3B49E,
);

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 25';
  final style = args.length > 1 ? args[1].toLowerCase() : 'modern';

  final palette = _paletteFor(style);
  final accentChoices = <int>[
    palette.accent,
    0xFFFFC46B,
    0xFFB4C0FF,
  ];
  final accent = accentChoices[_hash(name) % accentChoices.length];

  final opaque = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawBackground(opaque, palette);
  _drawSymbol(
    opaque,
    card: palette.card,
    accent: accent,
    bar: palette.bar,
    withShadow: true,
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(
    foreground,
    card: palette.card,
    accent: accent,
    bar: palette.bar,
    withShadow: false,
  );

  final dir = Directory('assets/icon');
  dir.createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote assets/icon/app_icon.png and '
      'assets/icon/app_icon_foreground.png for "$name" ($style).');
}

_Palette _paletteFor(String style) {
  if (style.contains('vibrant') || style.contains('playful')) {
    return _vibrant;
  }
  if (style.contains('warm') || style.contains('classic')) {
    return _warm;
  }
  return _modern;
}

int _hash(String value) {
  var hash = 0;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

void _drawBackground(img.Image image, _Palette palette) {
  final top = _lighten(palette.background, 0.10);
  final bottom = _darken(palette.background, 0.14);
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: _lerp(top, bottom, t),
      alphaBlend: false,
    );
  }

  img.drawCircle(
    image,
    x: 512,
    y: 430,
    radius: 430,
    color: _withAlpha(_lighten(palette.background, 0.45), 60),
    antialias: true,
  );
  img.drawCircle(
    image,
    x: 780,
    y: 210,
    radius: 120,
    color: _withAlpha(_lighten(palette.background, 0.60), 36),
    antialias: true,
  );
}

void _drawSymbol(
  img.Image image, {
  required int card,
  required int accent,
  required int bar,
  required bool withShadow,
}) {
  const left = 232;
  const top = 300;
  const right = 792;
  const bottom = 724;
  const radius = 84;

  if (withShadow) {
    img.fillRect(
      image,
      x1: left + 6,
      y1: top + 22,
      x2: right + 6,
      y2: bottom + 22,
      color: img.ColorRgba8(0, 0, 0, 46),
      radius: radius,
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    color: _color(card),
    radius: radius,
  );

  final rows = <int>[400, 512, 624];
  final lineEnds = <int>[700, 664, 724];
  final onAccent = _isLight(accent)
      ? img.ColorRgba8(20, 30, 26, 255)
      : img.ColorRgba8(255, 255, 255, 255);

  for (var i = 0; i < rows.length; i++) {
    final cy = rows[i];
    img.drawCircle(
      image,
      x: 332,
      y: cy,
      radius: 36,
      color: _color(accent),
      antialias: true,
    );
    _drawCheck(image, 332, cy, 30, onAccent, 11);

    img.fillRect(
      image,
      x1: 400,
      y1: cy - 15,
      x2: lineEnds[i],
      y2: cy + 15,
      color: _color(bar),
      radius: 15,
    );
  }
}

void _drawCheck(
  img.Image image,
  int cx,
  int cy,
  int size,
  img.Color color,
  num thickness,
) {
  final ax = cx - (size * 0.42).round();
  final ay = cy + (size * 0.02).round();
  final bx = cx - (size * 0.10).round();
  final by = cy + (size * 0.34).round();
  final dx = cx + (size * 0.44).round();
  final dy = cy - (size * 0.34).round();

  img.drawLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: bx,
    y1: by,
    x2: dx,
    y2: dy,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final cap = (thickness / 2).round();
  for (final point in <List<int>>[
    [ax, ay],
    [bx, by],
    [dx, dy],
  ]) {
    img.drawCircle(
      image,
      x: point[0],
      y: point[1],
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

img.Color _color(int argb) => img.ColorRgba8(
      (argb >> 16) & 0xFF,
      (argb >> 8) & 0xFF,
      argb & 0xFF,
      255,
    );

img.Color _withAlpha(int argb, int alpha) => img.ColorRgba8(
      (argb >> 16) & 0xFF,
      (argb >> 8) & 0xFF,
      argb & 0xFF,
      alpha,
    );

img.Color _lerp(int a, int b, double t) => img.ColorRgba8(
      _mix((a >> 16) & 0xFF, (b >> 16) & 0xFF, t),
      _mix((a >> 8) & 0xFF, (b >> 8) & 0xFF, t),
      _mix(a & 0xFF, b & 0xFF, t),
      255,
    );

int _mix(int a, int b, double t) => (a + (b - a) * t).round().clamp(0, 255);

int _lighten(int argb, double amount) => _argb(_lerp(argb, 0xFFFFFFFF, amount));

int _darken(int argb, double amount) => _argb(_lerp(argb, 0xFF000000, amount));

int _argb(img.Color color) =>
    (color.a.toInt() << 24) |
    (color.r.toInt() << 16) |
    (color.g.toInt() << 8) |
    color.b.toInt();

bool _isLight(int argb) {
  final r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF;
  final b = argb & 0xFF;
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 > 0.6;
}
