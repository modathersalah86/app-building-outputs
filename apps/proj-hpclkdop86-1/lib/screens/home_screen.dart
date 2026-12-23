import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/memorial_artwork.dart';
import '../widgets/memorial_card.dart';
import '../widgets/memorial_widgets.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onExplore,
    required this.onAbout,
  });

  final MemorialController controller;
  final VoidCallback onExplore;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final List<MemorialItem> items = controller.items;
        final MemorialItem featured = controller.featured;
        final List<MemorialItem> more = items
            .where((MemorialItem item) => item.id != featured.id)
            .take(6)
            .toList(growable: false);
        final int martyrCount = items
            .where((MemorialItem item) => item.kind == MemorialKind.martyr)
            .length;
        final int armyCount = items.length - martyrCount;
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final double extraHeight =
            (textScale - 1).clamp(0.0, 1.5).toDouble() * 128;
        final double cardHeight = 282 + extraHeight;

        return CustomScrollView(
          key: const PageStorageKey<String>('home-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              pinned: true,
              title: const Text('نصب تذكاري'),
              actions: <Widget>[
                IconButton(
                  tooltip: 'عن النصب',
                  onPressed: onAbout,
                  icon: const Icon(Icons.info_outline_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: _HeroBanner(
                  itemCount: items.length,
                  martyrCount: martyrCount,
                  armyCount: armyCount,
                  onExplore: onExplore,
                  onAbout: onAbout,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SectionHeading(
                  title: 'ذكرى اليوم',
                  trailing: Icon(
                    Icons.auto_awesome_rounded,
                    color: scheme.tertiary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: _FeaturedCard(
                  item: featured,
                  controller: controller,
                  onTap: () => openMemorialDetail(
                    context,
                    controller: controller,
                    item: featured,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SectionHeading(
                  title: 'من المعرض',
                  trailing: TextButton(
                    onPressed: onExplore,
                    child: const Text('عرض الكل'),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: cardHeight,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: more.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final MemorialItem item = more[index];
                    return SizedBox(
                      width: 188,
                      child: MemorialCard(
                        item: item,
                        controller: controller,
                        onTap: () => openMemorialDetail(
                          context,
                          controller: controller,
                          item: item,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SectionHeading(title: 'كلمة وفاء'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 36),
              sliver: SliverToBoxAdapter(child: _ClosingQuote()),
            ),
          ],
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.itemCount,
    required this.martyrCount,
    required this.armyCount,
    required this.onExplore,
    required this.onAbout,
  });

  final int itemCount;
  final int martyrCount;
  final int armyCount;
  final VoidCallback onExplore;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[AppColors.heroStart, AppColors.heroEnd],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.heroEnd.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.35 : 0.22,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(painter: _HeroBackdropPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 15,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'مساحة للذكرى',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.4,
                  child: Text(
                    'لكلِّ شهيدٍ حكاية،\nولكلِّ تضحيةٍ ذكرى.',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'نصبٌ رقميٌّ يجمع صور جيش السودان وشهدائه، ليحفظ للوطن وجهًا لا يُنسى.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: onExplore,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.goldInk,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('استكشف المعرض'),
                    ),
                    TextButton.icon(
                      onPressed: onAbout,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('عن النصب'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: <Widget>[
                    _HeroStat(
                      value: arabicDigits(itemCount),
                      label: 'لوحات وحكايات',
                    ),
                    _HeroStat(value: arabicDigits(martyrCount), label: 'شهداء'),
                    _HeroStat(
                      value: arabicDigits(armyCount),
                      label: 'لوحات جيش',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset origin = Offset(size.width * 0.9, size.height * 0.02);
    final double diagonal = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final Paint ray = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 6; i++) {
      final double angle = math.pi * (0.58 + i * 0.075);
      final Offset direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        origin + direction * 40,
        origin + direction * diagonal,
        ray,
      );
    }

    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.07);
    final Offset ringCenter = Offset(size.width * 0.04, size.height * 0.96);
    for (final double radius in <double>[110, 175, 240, 305]) {
      canvas.drawCircle(ringCenter, radius, ring);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.item,
    required this.controller,
    required this.onTap,
  });

  final MemorialItem item;
  final MemorialController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      height: 280,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              MemorialArtwork(item: item, large: true),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: <double>[0.3, 0.62, 1],
                    colors: <Color>[
                      Colors.transparent,
                      Color(0x59000000),
                      Color(0xDB000000),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: ArtworkKindChip(kind: item.kind, extended: true),
              ),
              PositionedDirectional(
                top: 6,
                end: 6,
                child: FavoriteOverlayButton(
                  item: item,
                  controller: controller,
                ),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${item.tag} · ${item.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              height: 1.4,
                            ),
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
    );
  }
}

class _ClosingQuote extends StatelessWidget {
  const _ClosingQuote();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.format_quote_rounded, color: scheme.tertiary, size: 30),
          const SizedBox(height: 6),
          Text(
            'الوطنُ لا ينسى من أعطاه أغلى ما يملك.',
            style: theme.textTheme.titleLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Container(
                width: 24,
                height: 2,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'نصب تذكاري',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
