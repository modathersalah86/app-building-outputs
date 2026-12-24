import 'package:flutter/material.dart';

import '../state/weather_controller.dart';
import '../ui/common_widgets.dart';
import '../utils/arabic_labels.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.controller,
    required this.onOpenCity,
    required this.onExplore,
  });

  final WeatherController controller;
  final ValueChanged<String> onOpenCity;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final favorites = controller.favoriteCities;
        return CustomScrollView(
          primary: false,
          key: const PageStorageKey('favorites-scroll'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('المفضلة'),
              actions: [
                UnitToggleButton(controller: controller),
              ],
            ),
            if (favorites.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: 'لا مدن مفضلة بعد',
                  message:
                      'أضف المدن التي تهمك من بطاقة الطقس أو من قائمة المدن لتتابعها هنا بسرعة.',
                  actionLabel: 'استكشف المدن',
                  actionIcon: Icons.explore_rounded,
                  onAction: onExplore,
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: scheme.error.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 19,
                              color: scheme.error,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${citiesCountLabel(favorites.length)} في مفضلتك',
                              style: textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'اضغط على أي مدينة لعرض تفاصيل طقسها، أو على القلب لإزالتها.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) return const SizedBox(height: 12);
                      final city = favorites[index ~/ 2];
                      return CityWeatherCard(
                        city: city,
                        controller: controller,
                        onTap: () => onOpenCity(city.id),
                      );
                    },
                    childCount: favorites.length * 2 - 1,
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
