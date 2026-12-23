import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import '../theme/app_theme.dart';
import '../utils/favorite_feedback.dart';

class ArtworkKindChip extends StatelessWidget {
  const ArtworkKindChip({super.key, required this.kind, this.extended = false});

  final MemorialKind kind;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(kind.icon, size: 14, color: AppColors.gold),
          const SizedBox(width: 4),
          Text(
            extended ? kind.label : kind.shortLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteOverlayButton extends StatelessWidget {
  const FavoriteOverlayButton({
    super.key,
    required this.item,
    required this.controller,
  });

  final MemorialItem item;
  final MemorialController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final bool selected = controller.isFavorite(item.id);
        return IconButton(
          tooltip: selected ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          onPressed: () =>
              toggleFavoriteWithFeedback(context, controller, item),
          style: IconButton.styleFrom(
            backgroundColor: Colors.black.withValues(alpha: 0.45),
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            side: BorderSide(
              color: Colors.white.withValues(alpha: selected ? 0.6 : 0.22),
            ),
          ),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Icon(
              selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey<bool>(selected),
              size: 22,
              color: selected ? AppColors.gold : Colors.white,
            ),
          ),
        );
      },
    );
  }
}

class FavoriteSurfaceButton extends StatelessWidget {
  const FavoriteSurfaceButton({
    super.key,
    required this.item,
    required this.controller,
  });

  final MemorialItem item;
  final MemorialController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final bool selected = controller.isFavorite(item.id);
        return IconButton(
          tooltip: selected ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          onPressed: () =>
              toggleFavoriteWithFeedback(context, controller, item),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Icon(
              selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey<bool>(selected),
              color: selected ? scheme.tertiary : scheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: theme.colorScheme.tertiary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) ...<Widget>[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class KindTextLabel extends StatelessWidget {
  const KindTextLabel({super.key, required this.kind});

  final MemorialKind kind;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(kind.icon, size: 14, color: theme.colorScheme.tertiary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            kind.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.tertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
