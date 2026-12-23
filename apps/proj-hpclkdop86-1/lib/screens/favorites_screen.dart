import 'package:flutter/material.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import '../utils/format.dart';
import '../widgets/bottom_sheets.dart';
import '../widgets/memorial_card.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.controller,
    required this.onExplore,
  });

  final MemorialController controller;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<MemorialItem> favorites = controller.favorites;
        return CustomScrollView(
          key: const PageStorageKey<String>('favorites-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(pinned: true, title: Text('المفضلة')),
            if (favorites.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyFavorites(onExplore: onExplore),
              )
            else ...<Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'حفظت ${arabicDigits(favorites.length)} من الحكايات',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () =>
                            showClearFavoritesSheet(context, controller),
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                        label: const Text('إزالة الكل'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final MemorialItem item = favorites[index];
                    final String tag = 'favorites-${item.id}';
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == favorites.length - 1 ? 0 : 12,
                      ),
                      child: MemorialListTile(
                        item: item,
                        controller: controller,
                        heroTag: tag,
                        onTap: () => openMemorialDetail(
                          context,
                          controller: controller,
                          item: item,
                          heroTag: tag,
                        ),
                      ),
                    );
                  }, childCount: favorites.length),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onExplore,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('تصفح المزيد من المعرض'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 38,
                color: scheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد حكايات محفوظة بعد',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'اضغط على القلب في أي لوحة لإضافتها هنا، والرجوع إليها متى شئت.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('استكشف المعرض'),
            ),
          ],
        ),
      ),
    );
  }
}
