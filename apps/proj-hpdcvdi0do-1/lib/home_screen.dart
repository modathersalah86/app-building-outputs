import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int tab, {String? category}) onOpenTab;

  const HomeScreen({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phrase = state.dailyPhrase;
    final favorite = state.isFavorite(phrase.id);

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('تعلم التواضع'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const _WelcomeHero(),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome_rounded,
                                        size: 20, color: scheme.tertiary),
                                    const SizedBox(width: 6),
                                    Text('كلمة اليوم',
                                        style: theme.textTheme.titleMedium),
                                  ],
                                ),
                                CategoryPill(categoryId: phrase.categoryId),
                              ],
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
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(height: 1.55),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        phrase.insight,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              showPhraseSheet(context, phrase);
                            },
                            icon: const Icon(Icons.menu_book_rounded),
                            label: const Text('تأمل الكلمة'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              state.cycleDailyPhrase();
                            },
                            icon: const Icon(Icons.shuffle_rounded),
                            label: const Text('كلمة أخرى'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _JourneyCard(),
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'ماذا تجد هنا؟',
                subtitle: 'اختر ما يناسب قلبك اليوم.',
              ),
              const SizedBox(height: 12),
              _ExploreGrid(onOpenTab: onOpenTab),
              const SizedBox(height: 24),
              const _KokachanNote(),
            ]),
          ),
        ),
      ],
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            left: -50,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.10),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -40,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandMark(size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'كوكشن',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            'رفيقك الهادئ في رحلة التواضع',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'التواضع لا ينقص من قدرك، بل يزيدك قربًا من القلوب.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'كلمات قصيرة، ومواقف صادقة، وطريق ألطف للتعامل مع النفس والناس.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TonalIcon(
                icon: Icons.eco_rounded,
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('رحلتك الهادئة', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'كل خطوة صغيرة تكفي.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LinearProgressIndicator(
            value: state.journeyProgress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
            semanticsLabel: 'تقدم الرحلة',
          ),
          const SizedBox(height: 10),
          Text(
            'أنجزت ${state.journeyDone} من ${state.journeyTotal} خطوة',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatChip(
                icon: Icons.menu_book_rounded,
                label: '${state.learnedCount} من ${phrases.length} كلمة',
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
              _StatChip(
                icon: Icons.handshake_rounded,
                label: '${state.readGuideCount} من ${guides.length} أدلة',
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
              ),
              _StatChip(
                icon: Icons.favorite_rounded,
                label:
                    '${state.correctScenarioCount} من ${scenarios.length} مواقف',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

class _ExploreItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color iconBackground;
  final Color iconForeground;
  final int tab;
  final String? category;

  const _ExploreItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.iconBackground,
    required this.iconForeground,
    required this.tab,
    this.category,
  });
}

class _ExploreGrid extends StatelessWidget {
  final void Function(int tab, {String? category}) onOpenTab;

  const _ExploreGrid({required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = [
      _ExploreItem(
        title: 'كلمات متواضعة',
        subtitle: '${phrases.length} عبارة قصيرة',
        icon: Icons.auto_stories_rounded,
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
        iconBackground: scheme.surface.withValues(alpha: 0.55),
        iconForeground: scheme.onPrimaryContainer,
        tab: 1,
        category: 'all',
      ),
      _ExploreItem(
        title: 'فن التعامل',
        subtitle: 'وقار ورحمة',
        icon: Icons.handshake_rounded,
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
        iconBackground: scheme.surface.withValues(alpha: 0.55),
        iconForeground: scheme.onSecondaryContainer,
        tab: 2,
      ),
      _ExploreItem(
        title: 'أمانة ووفاء',
        subtitle: 'لا تلاعب ولا خيانة',
        icon: Icons.favorite_rounded,
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
        iconBackground: scheme.surface.withValues(alpha: 0.55),
        iconForeground: scheme.onTertiaryContainer,
        tab: 3,
      ),
      _ExploreItem(
        title: 'كلمات عن الحب',
        subtitle: 'حب بلا أقنعة',
        icon: Icons.volunteer_activism_rounded,
        background: scheme.surfaceContainerHigh,
        foreground: scheme.onSurface,
        iconBackground: scheme.primaryContainer,
        iconForeground: scheme.onPrimaryContainer,
        tab: 1,
        category: 'love',
      ),
    ];

    const gap = 12.0;
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ExploreTile(
                    item: items[i],
                    onTap: () =>
                        onOpenTab(items[i].tab, category: items[i].category),
                  ),
                ),
                const SizedBox(width: gap),
                Expanded(
                  child: _ExploreTile(
                    item: items[i + 1],
                    onTap: () => onOpenTab(items[i + 1].tab,
                        category: items[i + 1].category),
                  ),
                ),
              ],
            ),
          ),
          if (i + 2 < items.length) const SizedBox(height: gap),
        ],
      ],
    );
  }
}

class _ExploreTile extends StatelessWidget {
  final _ExploreItem item;
  final VoidCallback onTap;

  const _ExploreTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: item.background,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TonalIcon(
                icon: item.icon,
                background: item.iconBackground,
                foreground: item.iconForeground,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: item.foreground),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                style:
                    theme.textTheme.bodySmall?.copyWith(color: item.foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KokachanNote extends StatelessWidget {
  const _KokachanNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TonalIcon(
            icon: Icons.format_quote_rounded,
            background: semantic.successContainer,
            foreground: semantic.onSuccessContainer,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('همسة من كوكشن', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(
                  'ابدأ اليوم بكلمة ألطف مما اعتدت، وسترى أثرها في قلب من حولك.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
