import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'theme.dart';
import 'widgets.dart';

class PhrasesScreen extends StatelessWidget {
  const PhrasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visible = state.visiblePhrases;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('كلمات متواضعة'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip:
                  state.favoritesOnly ? 'عرض كل الكلمات' : 'عرض المحفوظات فقط',
              onPressed: () {
                HapticFeedback.selectionClick();
                state.toggleFavoritesOnly();
              },
              style: IconButton.styleFrom(
                backgroundColor: state.favoritesOnly
                    ? scheme.tertiaryContainer
                    : scheme.surfaceContainerHigh,
                foregroundColor: state.favoritesOnly
                    ? scheme.onTertiaryContainer
                    : scheme.onSurfaceVariant,
              ),
              icon: Icon(
                state.favoritesOnly
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: state.phraseCategory == 'all',
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    state.showCategory('all');
                  },
                ),
                for (final category in phraseCategories) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(category.label),
                    selected: state.phraseCategory == category.id,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      state.showCategory(category.id);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.favoritesOnly
                      ? 'المحفوظات: ${visible.length} كلمة'
                      : '${visible.length} كلمة',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (visible.isEmpty)
                _EmptyPhrases(onShowAll: state.showAllPhrases)
              else
                for (final phrase in visible)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PhraseCard(phrase: phrase),
                  ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _EmptyPhrases extends StatelessWidget {
  final VoidCallback onShowAll;

  const _EmptyPhrases({required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          TonalIcon(
            icon: Icons.favorite_border_rounded,
            background: scheme.tertiaryContainer,
            foreground: scheme.onTertiaryContainer,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد كلمات محفوظة بعد',
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'اضغط على القلب في أي كلمة لتجدها هنا، وتعود إليها وقتما تشاء.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              onShowAll();
            },
            icon: const Icon(Icons.grid_view_rounded),
            label: const Text('عرض كل الكلمات'),
          ),
        ],
      ),
    );
  }
}

class _PhraseCard extends StatelessWidget {
  final HumblePhrase phrase;

  const _PhraseCard({required this.phrase});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final learned = state.isLearned(phrase.id);
    final favorite = state.isFavorite(phrase.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          showPhraseSheet(context, phrase);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CategoryPill(categoryId: phrase.categoryId),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: favorite ? 'إزالة من المحفوظات' : 'احفظ الكلمة',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      state.toggleFavorite(phrase.id);
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: favorite
                          ? scheme.tertiaryContainer
                          : scheme.surfaceContainerHigh,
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
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phrase.text,
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          learned
                              ? Icons.check_circle_rounded
                              : Icons.menu_book_outlined,
                          size: 18,
                          color: learned
                              ? semantic.success
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            learned ? 'أتقنتها' : 'اضغط للتأمل والتطبيق',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: learned
                                  ? semantic.success
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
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
