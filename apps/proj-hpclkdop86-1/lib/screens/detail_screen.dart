import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import '../utils/favorite_feedback.dart';
import '../widgets/memorial_artwork.dart';
import '../widgets/memorial_widgets.dart';

Future<void> openMemorialDetail(
  BuildContext context, {
  required MemorialController controller,
  required MemorialItem item,
  String? heroTag,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => MemorialDetailScreen(
        controller: controller,
        item: item,
        heroTag: heroTag,
      ),
    ),
  );
}

class MemorialDetailScreen extends StatelessWidget {
  const MemorialDetailScreen({
    super.key,
    required this.controller,
    required this.item,
    this.heroTag,
  });

  final MemorialController controller;
  final MemorialItem item;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final bool favorite = controller.isFavorite(item.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              item.kind == MemorialKind.martyr ? 'ذكرى شهيد' : 'من ذاكرة الجيش',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              IconButton(
                tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                onPressed: () =>
                    toggleFavoriteWithFeedback(context, controller, item),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    favorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(favorite),
                    color: favorite ? scheme.tertiary : null,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _DetailArtwork(item: item, heroTag: heroTag),
                        const SizedBox(height: 20),
                        KindTextLabel(kind: item.kind),
                        const SizedBox(height: 6),
                        Text(item.title, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 6),
                        Text(
                          '${item.tag} · ${item.unit}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            InfoPill(
                              icon: Icons.place_outlined,
                              label: item.region,
                            ),
                            InfoPill(
                              icon: Icons.auto_awesome_rounded,
                              label: item.dateLabel,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _QuoteCard(quote: item.quote),
                        const SizedBox(height: 28),
                        const SectionHeading(title: 'الحكاية'),
                        const SizedBox(height: 10),
                        Text(item.story, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 28),
                        SectionHeading(
                          title: item.kind == MemorialKind.martyr
                              ? 'بطاقة الذكرى'
                              : 'بطاقة اللوحة',
                        ),
                        const SizedBox(height: 12),
                        _FactsCard(item: item),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => toggleFavoriteWithFeedback(
                              context,
                              controller,
                              item,
                            ),
                            icon: Icon(
                              favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                            ),
                            label: Text(
                              favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('العودة إلى المعرض'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'محتوى رمزي تكريمي، لا يمثل سجلًا رسميًا للأسماء أو الوقائع.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailArtwork extends StatelessWidget {
  const _DetailArtwork({required this.item, this.heroTag});

  final MemorialItem item;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final Widget artwork = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            MemorialArtwork(item: item, large: true),
            PositionedDirectional(
              top: 12,
              start: 12,
              child: ArtworkKindChip(kind: item.kind, extended: true),
            ),
          ],
        ),
      ),
    );
    if (heroTag == null) {
      return artwork;
    }
    return Hero(tag: heroTag!, child: artwork);
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote});

  final String quote;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.format_quote_rounded,
            size: 30,
            color: scheme.onTertiaryContainer,
          ),
          const SizedBox(height: 6),
          Text(
            '«$quote»',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onTertiaryContainer,
              height: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.item});

  final MemorialItem item;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          _FactRow(
            icon: Icons.military_tech_outlined,
            label: item.kind.rankLabel,
            value: item.tag,
          ),
          const Divider(indent: 16, endIndent: 16),
          _FactRow(
            icon: Icons.groups_outlined,
            label: 'الوحدة',
            value: item.unit,
          ),
          const Divider(indent: 16, endIndent: 16),
          _FactRow(
            icon: Icons.place_outlined,
            label: 'المكان',
            value: item.region,
          ),
          const Divider(indent: 16, endIndent: 16),
          _FactRow(
            icon: Icons.auto_awesome_rounded,
            label: item.kind.dateFieldLabel,
            value: item.dateLabel,
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
