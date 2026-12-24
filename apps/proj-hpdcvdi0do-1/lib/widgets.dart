import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'theme.dart';

({Color background, Color foreground}) categoryPalette(
    BuildContext context, String categoryId) {
  final scheme = Theme.of(context).colorScheme;
  return switch (categoryId) {
    'love' => (
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer
      ),
    'trust' => (
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer
      ),
    _ => (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer
      ),
  };
}

class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        Icons.volunteer_activism_rounded,
        color: scheme.onPrimary,
        size: size * 0.56,
      ),
    );
  }
}

class TonalIcon extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  const TonalIcon({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: foreground, size: size * 0.52),
    );
  }
}

class CategoryPill extends StatelessWidget {
  final String categoryId;

  const CategoryPill({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final category = categoryById(categoryId);
    final palette = categoryPalette(context, categoryId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 16, color: palette.foreground),
          const SizedBox(width: 6),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.foreground,
                ),
          ),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: trailing!,
          ),
      ],
    );
  }
}

class InsightBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color background;
  final Color foreground;

  const InsightBlock({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style:
                      theme.textTheme.titleSmall?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

Future<void> showPhraseSheet(BuildContext context, HumblePhrase phrase) {
  final state = AppScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final semantic = AppSemanticColors.of(sheetContext);
      return AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final theme = Theme.of(context);
          final learned = state.isLearned(phrase.id);
          final favorite = state.isFavorite(phrase.id);
          return DraggableScrollableSheet(
            initialChildSize: 0.8,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            snap: true,
            snapSizes: const [0.8, 0.95],
            expand: false,
            builder: (context, scrollController) {
              return Material(
                color: scheme.surfaceContainerLow,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    24,
                    12,
                    24,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: CategoryPill(categoryId: phrase.categoryId),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip:
                              favorite ? 'إزالة من المحفوظات' : 'احفظ الكلمة',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            state.toggleFavorite(phrase.id);
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: favorite
                                ? scheme.tertiaryContainer
                                : scheme.surfaceContainerHighest,
                            foregroundColor: favorite
                                ? scheme.onTertiaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                          icon: Icon(
                            favorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      phrase.text,
                      style:
                          theme.textTheme.headlineSmall?.copyWith(height: 1.55),
                    ),
                    const SizedBox(height: 20),
                    InsightBlock(
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'لماذا هذه الكلمة؟',
                      body: phrase.insight,
                      background: scheme.surfaceContainerHigh,
                      foreground: scheme.onSurface,
                    ),
                    const SizedBox(height: 12),
                    InsightBlock(
                      icon: Icons.spa_rounded,
                      title: 'تطبيق اليوم',
                      body: phrase.practice,
                      background: scheme.primaryContainer,
                      foreground: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(height: 20),
                    if (!learned)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            state.toggleLearned(phrase.id);
                          },
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('أتقنت الكلمة'),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
                        decoration: BoxDecoration(
                          color: semantic.successContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: semantic.onSuccessContainer,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'أحسنت، أضفتها إلى رحلتك.',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: semantic.onSuccessContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  state.toggleLearned(phrase.id);
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: semantic.onSuccessContainer,
                                ),
                                child: const Text('إلغاء الإتقان'),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  );
}
