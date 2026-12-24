import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/weather_city.dart';
import '../state/weather_controller.dart';
import '../ui/common_widgets.dart';
import '../utils/arabic_labels.dart';

class CitiesScreen extends StatefulWidget {
  const CitiesScreen({
    super.key,
    required this.controller,
    required this.onOpenCity,
  });

  final WeatherController controller;
  final ValueChanged<String> onOpenCity;

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.query);
    widget.controller.addListener(_syncSearchField);
  }

  @override
  void didUpdateWidget(covariant CitiesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncSearchField);
      widget.controller.addListener(_syncSearchField);
      _syncSearchField();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchField);
    _searchController.dispose();
    super.dispose();
  }

  void _syncSearchField() {
    final query = widget.controller.query;
    if (_searchController.text == query) return;
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  void _resetFilters() {
    HapticFeedback.selectionClick();
    _searchController.clear();
    widget.controller.resetFilters();
  }

  Future<void> _openFilterSheet() async {
    HapticFeedback.selectionClick();
    await showAppSheet<void>(
      context,
      initialSize: 0.82,
      minSize: 0.55,
      maxSize: 0.95,
      builder: (sheetContext, scrollController) => _FilterSheet(
        controller: widget.controller,
        scrollController: scrollController,
        onReset: _resetFilters,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final cities = controller.filteredCities;
        return CustomScrollView(
          primary: false,
          key: const PageStorageKey('cities-scroll'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('مدن السودان'),
              actions: [
                UnitToggleButton(controller: controller),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchBar(
                      controller: _searchController,
                      hintText: 'ابحث عن مدينة أو ولاية',
                      leading: Icon(
                        Icons.search_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      trailing: [
                        if (controller.query.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _searchController.clear();
                              controller.setQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'مسح البحث',
                          ),
                      ],
                      onChanged: controller.setQuery,
                      textInputAction: TextInputAction.search,
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          AppChoicePill(
                            label: 'الكل',
                            selected: controller.conditionFilter == null,
                            onSelected: (_) =>
                                controller.setConditionFilter(null),
                          ),
                          for (final condition in WeatherCondition.values) ...[
                            const SizedBox(width: 8),
                            AppChoicePill(
                              label: condition.label,
                              selected:
                                  controller.conditionFilter == condition,
                              onSelected: (selected) =>
                                  controller.setConditionFilter(
                                selected ? condition : null,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          cities.isEmpty
                              ? 'لا توجد نتائج'
                              : citiesCountLabel(cities.length),
                          style: textTheme.titleMedium,
                        ),
                        OutlinedButton.icon(
                          onPressed: _openFilterSheet,
                          icon: Badge(
                            isLabelVisible: controller.advancedFilterCount > 0,
                            label: Text('${controller.advancedFilterCount}'),
                            child: const Icon(Icons.tune_rounded, size: 20),
                          ),
                          label: const Text('تصفية'),
                        ),
                        if (controller.hasActiveFilters)
                          TextButton(
                            onPressed: _resetFilters,
                            child: const Text('مسح الكل'),
                          ),
                      ],
                    ),
                    if (_hasSummaryChips(controller)) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (controller.stateFilter != null)
                            AppActiveFilterChip(
                              label: 'الولاية: ${controller.stateFilter}',
                              onDeleted: () => controller.setStateFilter(null),
                            ),
                          if (controller.favoritesOnly)
                            AppActiveFilterChip(
                              label: 'المفضلة فقط',
                              onDeleted: () =>
                                  controller.setFavoritesOnly(false),
                            ),
                          if (controller.sort != CitySort.recommended)
                            AppActiveFilterChip(
                              label: 'الترتيب: ${controller.sort.label}',
                              onDeleted: () =>
                                  controller.setSort(CitySort.recommended),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (cities.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'لم نعثر على مدينة مطابقة',
                  message: controller.favoritesOnly && controller.favoriteCities.isEmpty
                      ? 'لا توجد مدن مفضلة بعد. أضف بعض المدن أو عدّل الفلاتر الحالية.'
                      : 'جرّب تعديل كلمة البحث أو مسح بعض الفلاتر لعرض مدن أخرى.',
                  actionLabel: 'مسح الفلاتر',
                  actionIcon: Icons.filter_alt_off_rounded,
                  onAction: _resetFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) return const SizedBox(height: 12);
                      final city = cities[index ~/ 2];
                      return CityWeatherCard(
                        city: city,
                        controller: controller,
                        onTap: () => widget.onOpenCity(city.id),
                      );
                    },
                    childCount: cities.length * 2 - 1,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  bool _hasSummaryChips(WeatherController controller) {
    return controller.stateFilter != null ||
        controller.favoritesOnly ||
        controller.sort != CitySort.recommended;
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({
    required this.controller,
    required this.scrollController,
    required this.onReset,
  });

  final WeatherController controller;
  final ScrollController scrollController;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final cities = controller.filteredCities;

        return ListView(
          controller: scrollController,
          padding: EdgeInsets.only(top: 12, bottom: bottomInset + 24),
          children: [
            const SheetGrabHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: SheetHeader(
                title: 'تصفية النتائج',
                subtitle: cities.isEmpty
                    ? 'لا توجد مدن مطابقة للفلاتر الحالية'
                    : 'سيظهر ${citiesCountLabel(cities.length)}',
                onClose: () => Navigator.of(context).pop(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FilterLabel('الولاية'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppChoicePill(
                        label: 'كل الولايات',
                        selected: controller.stateFilter == null,
                        onSelected: (_) => controller.setStateFilter(null),
                      ),
                      for (final state in controller.states)
                        AppChoicePill(
                          label: state,
                          selected: controller.stateFilter == state,
                          onSelected: (selected) => controller.setStateFilter(
                            selected ? state : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _FilterLabel('حالة الطقس'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppChoicePill(
                        label: 'كل الحالات',
                        selected: controller.conditionFilter == null,
                        onSelected: (_) =>
                            controller.setConditionFilter(null),
                      ),
                      for (final condition in WeatherCondition.values)
                        AppChoicePill(
                          label: condition.label,
                          selected: controller.conditionFilter == condition,
                          onSelected: (selected) =>
                              controller.setConditionFilter(
                            selected ? condition : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _FilterLabel('الترتيب'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sort in CitySort.values)
                        AppChoicePill(
                          label: sort.label,
                          selected: controller.sort == sort,
                          onSelected: (selected) {
                            if (selected) controller.setSort(sort);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Material(
                    color: scheme.surfaceContainerHigh,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SwitchListTile(
                      value: controller.favoritesOnly,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        controller.setFavoritesOnly(value);
                      },
                      secondary: Icon(
                        Icons.favorite_rounded,
                        color: scheme.error,
                      ),
                      title: Text('المفضلة فقط', style: textTheme.titleMedium),
                      subtitle: Text(
                        'اعرض المدن المحفوظة في مفضلتك فقط.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('عرض النتائج'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: controller.hasActiveFilters ? onReset : null,
                      child: const Text('إعادة تعيين الفلاتر'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
