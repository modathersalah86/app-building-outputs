import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const SeaPoetryApp());
}

const Color _lightAccent = Color(0xFF2F6E73);
const Color _darkAccent = Color(0xFF8ABDC0);

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final bg = dark ? const Color(0xFF0F1214) : const Color(0xFFF7F5F1);
  final surface = dark ? const Color(0xFF171B1E) : const Color(0xFFFFFFFF);
  final ink = dark ? const Color(0xFFECEAE4) : const Color(0xFF1C1D1F);
  final muted = dark ? const Color(0xFFA2A8AC) : const Color(0xFF686D72);
  final divider = dark ? const Color(0xFF272D31) : const Color(0xFFE4E0D9);
  final accent = dark ? _darkAccent : _lightAccent;
  final onAccent = dark ? const Color(0xFF0D1F21) : const Color(0xFFFFFFFF);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    secondary: accent,
    onSecondary: onAccent,
    error: dark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E),
    onError: dark ? const Color(0xFF601410) : const Color(0xFFFFFFFF),
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: muted,
    outline: muted,
    outlineVariant: divider,
    surfaceDim: bg,
    surfaceBright: surface,
    surfaceContainerLowest: surface,
    surfaceContainerLow: surface,
    surfaceContainer: surface,
    surfaceContainerHigh: surface,
    surfaceContainerHighest: surface,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    canvasColor: bg,
    dividerColor: divider,
    visualDensity: VisualDensity.standard,
  );

  final textTheme =
      base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              height: 1.4,
              color: ink,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.7,
              color: ink,
            ),
            labelLarge: base.textTheme.labelLarge?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          );

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: muted,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
    ),
  );
}

class SeaPoetryApp extends StatefulWidget {
  const SeaPoetryApp({super.key});

  @override
  State<SeaPoetryApp> createState() => _SeaPoetryAppState();
}

class _SeaPoetryAppState extends State<SeaPoetryApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme(Brightness current) {
    setState(() {
      _themeMode =
          current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شعر البحر',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _themeMode,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: PoetryHome(onToggleTheme: _toggleTheme),
    );
  }
}

enum SeaTime { dawn, day, dusk, night }

class SeaPalette {
  final Color sky;
  final Color sun;
  final Color sail;
  final List<Color> waves;
  final bool stars;

  const SeaPalette({
    required this.sky,
    required this.sun,
    required this.sail,
    required this.waves,
    this.stars = false,
  });
}

const Map<SeaTime, SeaPalette> _seaPalettes = {
  SeaTime.dawn: SeaPalette(
    sky: Color(0xFFE7DDD0),
    sun: Color(0xFFF8F1E4),
    sail: Color(0xFFFCF8F0),
    waves: [
      Color(0xFFA9BDC2),
      Color(0xFF7F9EA8),
      Color(0xFF5E838F),
      Color(0xFF436773),
    ],
  ),
  SeaTime.day: SeaPalette(
    sky: Color(0xFFDEE7E8),
    sun: Color(0xFFF7F4EA),
    sail: Color(0xFFFCFAF4),
    waves: [
      Color(0xFFA2BFC5),
      Color(0xFF7699A4),
      Color(0xFF517987),
      Color(0xFF38616F),
    ],
  ),
  SeaTime.dusk: SeaPalette(
    sky: Color(0xFFD9CFC6),
    sun: Color(0xFFF3E6D4),
    sail: Color(0xFFF8F2E6),
    waves: [
      Color(0xFF8FA3AA),
      Color(0xFF667F89),
      Color(0xFF48636E),
      Color(0xFF304C57),
    ],
  ),
  SeaTime.night: SeaPalette(
    sky: Color(0xFF1D2931),
    sun: Color(0xFFE9E3D5),
    sail: Color(0xFFDDD8CC),
    waves: [
      Color(0xFF35505C),
      Color(0xFF29414C),
      Color(0xFF1E333D),
      Color(0xFF152730),
    ],
    stars: true,
  ),
};

class Poem {
  final String poet;
  final List<String> lines;
  final SeaTime time;

  const Poem({required this.poet, required this.lines, required this.time});
}

const List<Poem> _poems = [
  Poem(
    poet: 'علي محمود طه',
    lines: [
      'أَيْنَ مِنْ عَيْنِي هَاتِيكَ الْمَجَالِي',
      'يَا عَرُوسَ الْبَحْرِ يَا حُلْمَ الْخَيَالِ',
    ],
    time: SeaTime.dawn,
  ),
  Poem(
    poet: 'حافظ إبراهيم',
    lines: [
      'أَنَا الْبَحْرُ فِي أَحْشَائِهِ الدُّرُّ كَامِنٌ',
      'فَهَلْ سَأَلُوا الْغَوَّاصَ عَنْ صَدَفَاتِي',
    ],
    time: SeaTime.day,
  ),
  Poem(
    poet: 'من وحي البحر',
    lines: [
      'عَلَى صَفْحَةِ الْبَحْرِ يَنْسَابُ ضَوْءٌ',
      'وَتَهْمِسُ أَمْوَاجُهُ بِالْقَصِيدِ',
    ],
    time: SeaTime.dusk,
  ),
  Poem(
    poet: 'أبو الطيب المتنبي',
    lines: [
      'وَلَيْلٍ كَمَوْجِ الْبَحْرِ أَرْخَى سُدُولَهُ',
      'عَلَيَّ بِأَنْوَاعِ الْهُمُومِ لِيَبْتَلِي',
    ],
    time: SeaTime.night,
  ),
];

class Seascape extends StatelessWidget {
  const Seascape({super.key, required this.time});

  final SeaTime time;

  @override
  Widget build(BuildContext context) {
    final palette = _seaPalettes[time]!;
    return Semantics(
      image: true,
      label: 'لوحة للبحر: ${_timeLabel(time)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: CustomPaint(
            painter: _SeascapePainter(time, palette),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

String _timeLabel(SeaTime time) {
  switch (time) {
    case SeaTime.dawn:
      return 'الفجر';
    case SeaTime.day:
      return 'النهار';
    case SeaTime.dusk:
      return 'الغروب';
    case SeaTime.night:
      return 'الليل';
  }
}

class _SeascapePainter extends CustomPainter {
  const _SeascapePainter(this.time, this.palette);

  final SeaTime time;
  final SeaPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.56;

    canvas.drawRect(Offset.zero & size, Paint()..color = palette.sky);

    if (palette.stars) {
      final starPaint = Paint()..color = palette.sun.withValues(alpha: 0.8);
      const stars = [
        Offset(0.17, 0.17),
        Offset(0.34, 0.11),
        Offset(0.50, 0.22),
        Offset(0.87, 0.14),
      ];
      for (final star in stars) {
        canvas.drawCircle(
          Offset(star.dx * w, star.dy * h),
          math.max(1.1, w * 0.004),
          starPaint,
        );
      }
    }

    final sunX = time == SeaTime.dawn
        ? 0.64
        : (time == SeaTime.dusk ? 0.66 : 0.68);
    final sunY = time == SeaTime.dusk
        ? 0.41
        : (time == SeaTime.night ? 0.30 : 0.31);
    final sunR = time == SeaTime.dusk
        ? w * 0.115
        : (time == SeaTime.night ? w * 0.085 : w * 0.10);
    final sunCenter = Offset(w * sunX, h * sunY);

    canvas.drawCircle(sunCenter, sunR, Paint()..color = palette.sun);
    if (time == SeaTime.night) {
      canvas.drawCircle(
        Offset(sunCenter.dx + sunR * 0.42, sunCenter.dy - sunR * 0.22),
        sunR * 0.88,
        Paint()..color = palette.sky,
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(0, horizon, w, h - horizon),
      Paint()..color = palette.waves.last,
    );

    const amplitudes = [0.016, 0.019, 0.022, 0.025];
    const frequencies = [1.15, 1.0, 0.85, 0.72];
    for (var i = 0; i < 4; i++) {
      final baseY = horizon + h * (0.015 + i * 0.10);
      final amp = h * amplitudes[i];
      final wavelength = w / frequencies[i];
      final phase = i * 1.4 + time.index * 0.35;
      final path = Path()..moveTo(0, baseY + amp * math.sin(phase));
      for (double x = 4; x <= w; x += 4) {
        path.lineTo(
          x,
          baseY + amp * math.sin((x / wavelength) * math.pi * 2 + phase),
        );
      }
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(path, Paint()..color = palette.waves[i]);
    }

    for (var j = 0; j < 3; j++) {
      final width = w * (0.09 - j * 0.023);
      final height = math.max(2.0, h * 0.012);
      final rect = Rect.fromCenter(
        center: Offset(w * sunX, horizon + h * (0.06 + j * 0.075)),
        width: width,
        height: height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(height)),
        Paint()..color = palette.sun.withValues(alpha: 0.34 - j * 0.08),
      );
    }

    final boatX = w * 0.30;
    final boatY = horizon + h * 0.006;
    final sailPaint = Paint()..color = palette.sail;
    final sail = Path()
      ..moveTo(boatX, boatY - h * 0.27)
      ..lineTo(boatX, boatY - h * 0.045)
      ..lineTo(boatX + w * 0.085, boatY - h * 0.045)
      ..close();
    canvas.drawPath(sail, sailPaint);
    final hull = Path()
      ..moveTo(boatX - w * 0.075, boatY - h * 0.036)
      ..lineTo(boatX + w * 0.10, boatY - h * 0.036)
      ..lineTo(boatX + w * 0.062, boatY + h * 0.004)
      ..lineTo(boatX - w * 0.035, boatY + h * 0.004)
      ..close();
    canvas.drawPath(hull, sailPaint);
  }

  @override
  bool shouldRepaint(covariant _SeascapePainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.palette != palette;
  }
}

class PoetryHome extends StatefulWidget {
  const PoetryHome({super.key, required this.onToggleTheme});

  final ValueChanged<Brightness> onToggleTheme;

  @override
  State<PoetryHome> createState() => _PoetryHomeState();
}

class _PoetryHomeState extends State<PoetryHome> {
  int _index = 0;
  final Set<int> _favorites = <int>{};

  int get _count => _poems.length;
  Poem get _poem => _poems[_index];

  void _showNext() {
    setState(() => _index = (_index + 1) % _count);
  }

  void _showPrevious() {
    setState(() => _index = (_index - 1 + _count) % _count);
  }

  void _toggleFavorite() {
    setState(() {
      if (_favorites.contains(_index)) {
        _favorites.remove(_index);
      } else {
        _favorites.add(_index);
      }
    });
  }

  Duration _motion(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final motion = _motion(context);
    final isFavorite = _favorites.contains(_index);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'شعر البحر',
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () => widget.onToggleTheme(theme.brightness),
                        tooltip: dark ? 'الوضع النهاري' : 'الوضع الليلي',
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, thickness: 1, color: theme.dividerColor),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: motion,
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: Seascape(
                              key: ValueKey<int>(_index),
                              time: _poem.time,
                            ),
                          ),
                          const SizedBox(height: 28),
                          AnimatedSwitcher(
                            duration: motion,
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: Column(
                              key: ValueKey<int>(_index),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final line in _poem.lines)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text(
                                      line,
                                      textAlign: TextAlign.center,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontSize: 22,
                                        height: 1.85,
                                        fontWeight: FontWeight.w500,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '— ${_poem.poet}',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    IconButton(
                                      onPressed: _toggleFavorite,
                                      tooltip: isFavorite
                                          ? 'إزالة من المفضلة'
                                          : 'إضافة إلى المفضلة',
                                      icon: Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 22,
                                        color: isFavorite
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: theme.dividerColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: _showPrevious,
                        child: const Text('السابق'),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '${_arabicDigits(_index + 1)} / ${_arabicDigits(_count)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 14,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: _showNext,
                        child: const Text('التالي'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _arabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((char) => digits[int.parse(char)]).join();
}
