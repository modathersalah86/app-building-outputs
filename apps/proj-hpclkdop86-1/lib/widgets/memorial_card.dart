import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import 'memorial_artwork.dart';
import 'memorial_widgets.dart';

class MemorialCard extends StatelessWidget {
  const MemorialCard({
    super.key,
    required this.item,
    required this.controller,
    required this.onTap,
    this.heroTag,
  });

  final MemorialItem item;
  final MemorialController controller;
  final VoidCallback onTap;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Widget artwork = MemorialArtwork(item: item);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (heroTag == null)
                    artwork
                  else
                    Hero(tag: heroTag!, child: artwork),
                  PositionedDirectional(
                    top: 6,
                    start: 6,
                    child: ArtworkKindChip(kind: item.kind),
                  ),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: FavoriteOverlayButton(
                      item: item,
                      controller: controller,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.tag} · ${item.region}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MemorialListTile extends StatelessWidget {
  const MemorialListTile({
    super.key,
    required this.item,
    required this.controller,
    required this.onTap,
    this.heroTag,
  });

  final MemorialItem item;
  final MemorialController controller;
  final VoidCallback onTap;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Widget thumbnail = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 94,
        height: 94,
        child: MemorialArtwork(item: item, large: true),
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: <Widget>[
              if (heroTag == null)
                thumbnail
              else
                Hero(tag: heroTag!, child: thumbnail),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item.tag} · ${item.unit}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    KindTextLabel(kind: item.kind),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              FavoriteSurfaceButton(item: item, controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}
