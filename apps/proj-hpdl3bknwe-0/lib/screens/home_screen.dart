import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/weather_city.dart';
import '../state/weather_controller.dart';
import '../ui/common_widgets.dart';
import '../ui/weather_visuals.dart';
import '../utils/arabic_labels.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final city = controller.selectedCity;
        return CustomScrollView(
          primary: false,
          key: const PageStorageKey('home-scroll'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('طقس السودان'),
              actions: [
                UnitToggleButton(controller: controller),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const OfflineBadge(),
                      Text(
                        controller.todayLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _WeatherHero(
                    city: city,
                    controller: controller,
                    onChangeCity: () => _openCityPicker(context, controller),
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle(title: 'تفاصيل الطقس'),
                  const SizedBox(height: 12),
                  _MetricsGrid(city: city),
                  const SizedBox(height: 16),
                  _AdvisoryCard(city: city),
                  const SizedBox(height: 24),
                  const SectionTitle(title: 'الساعات القادمة'),
                  const SizedBox(height: 12),
                  _HourlyStrip(city: city, controller: controller),
                  const SizedBox(height: 24),
                  const SectionTitle(title: 'توقعات الأيام'),
                  const SizedBox(height: 12),
                  _DailyCard(city: city, controller: controller),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'نشرة محلية تجريبية محفوظة على الجهاز؛ تعمل دون اتصال بالإنترنت.',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<void> _openCityPicker(
  BuildContext context,
  WeatherController controller,
) async {
  HapticFeedback.selectionClick();
  final selectedId = await showAppSheet<String>(
    context,
    initialSize: 0.74,
    minSize: 0.5,
    maxSize: 0.94,
    builder: (sheetContext, scrollController) => _CityPickerSheet(
      controller: controller,
      scrollController: scrollController,
    ),
  );
  if (selectedId != null && context.mounted) {
    controller.selectCity(selectedId);
    HapticFeedback.lightImpact();
  }
}

class _WeatherHero extends StatelessWidget {
  const _WeatherHero({
    required this.city,
    required this.controller,
    required this.onChangeCity,
  });

  final WeatherCity city;
  final WeatherController controller;
  final VoidCallback onChangeCity;

  @override
  Widget build(BuildContext context) {
    final palette = context.weatherPalette;
    final textTheme = Theme.of(context).textTheme;
    final onHero = palette.onHero;
    final isFavorite = controller.isFavorite(city.id);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: HeroBackdropPainter(
                accent: palette.heroAccent,
                ink: onHero,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            city.name,
                            style: textTheme.headlineMedium?.copyWith(
                              color: onHero,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            city.state,
                            style: textTheme.bodyMedium?.copyWith(
                              color: onHero.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        controller.toggleFavorite(city.id);
                      },
                      isSelected: isFavorite,
                      style: IconButton.styleFrom(
                        backgroundColor: onHero.withValues(alpha: 0.12),
                        foregroundColor: onHero,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: Icon(Icons.favorite_border_rounded, color: onHero),
                      selectedIcon: Icon(
                        Icons.favorite_rounded,
                        color: palette.heroAccent,
                      ),
                      tooltip: isFavorite
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              controller.formatTemp(city.tempC),
                              style: textTheme.displayLarge?.copyWith(
                                color: onHero,
                                fontSize: 68,
                                height: 0.95,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: onHero.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  city.condition.icon,
                                  size: 18,
                                  color: palette.heroAccent,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    city.condition.label,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: onHero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'الإحساس ${controller.formatTemp(city.feelsLikeC)}  ·  العظمى ${controller.formatTemp(city.highC)}  ·  الصغرى ${controller.formatTemp(city.lowC)}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: onHero.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    WeatherArtwork(condition: city.condition, size: 104),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onChangeCity();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: onHero,
                    foregroundColor: palette.heroBottom,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  icon: const Icon(Icons.swap_vert_rounded),
                  label: const Text('تغيير المدينة'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

String _uvLabel(int uvIndex) {
  if (uvIndex <= 2) return 'منخفض';
  if (uvIndex <= 5) return 'معتدل';
  if (uvIndex <= 7) return 'مرتفع';
  if (uvIndex <= 10) return 'مرتفع جداً';
  return 'شديد';
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.city});

  final WeatherCity city;

  @override
  Widget build(BuildContext context) {
    final items = [
      _MetricData(
        icon: Icons.water_drop_outlined,
        value: '${city.humidity}%',
        label: 'الرطوبة النسبية',
      ),
      _MetricData(
        icon: Icons.air_rounded,
        value: '${city.windKmh} كم/س',
        label: 'الرياح ${city.windDirection}',
      ),
      _MetricData(
        icon: Icons.wb_sunny_outlined,
        value: _uvLabel(city.uvIndex),
        label: 'مؤشر الأشعة ${city.uvIndex} من 11',
      ),
      _MetricData(
        icon: Icons.visibility_rounded,
        value: '${city.visibilityKm} كم',
        label: 'مدى الرؤية',
      ),
    ];

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _MetricCard(data: items[0])),
              const SizedBox(width: 12),
              Expanded(child: _MetricCard(data: items[1])),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _MetricCard(data: items[2])),
              const SizedBox(width: 12),
              Expanded(child: _MetricCard(data: items[3])),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              data.icon,
              size: 21,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.value,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.label,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvisoryCard extends StatelessWidget {
  const _AdvisoryCard({required this.city});

  final WeatherCity city;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final tint = city.condition.colorIn(context.weatherPalette);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint.withValues(
          alpha: brightness == Brightness.light ? 0.10 : 0.16,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tint.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.72),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.tips_and_updates_outlined,
              size: 21,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ملاحظة اليوم', style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  city.advisory,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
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

class _HourlyStrip extends StatelessWidget {
  const _HourlyStrip({required this.city, required this.controller});

  final WeatherCity city;
  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < city.hourly.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              _HourCard(
                hour: city.hourly[i],
                controller: controller,
                highlighted: i == 0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HourCard extends StatelessWidget {
  const _HourCard({
    required this.hour,
    required this.controller,
    required this.highlighted,
  });

  final HourForecast hour;
  final WeatherController controller;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.weatherPalette;
    final foreground = highlighted
        ? scheme.onPrimaryContainer
        : scheme.onSurface;

    return Container(
      constraints: const BoxConstraints(minWidth: 82),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primaryContainer
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted
              ? scheme.primary.withValues(alpha: 0.25)
              : scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hour.label,
            style: textTheme.labelMedium?.copyWith(
              color: highlighted
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ConditionIconBadge(condition: hour.condition, size: 36),
          const SizedBox(height: 10),
          Text(
            controller.formatTemp(hour.tempC),
            style: textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hour.precipitationChance > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  size: 12,
                  color: hour.condition.colorIn(palette),
                ),
                const SizedBox(width: 2),
                Text(
                  '${hour.precipitationChance}%',
                  style: textTheme.labelSmall?.copyWith(
                    color: highlighted
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.city, required this.controller});

  final WeatherCity city;
  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < city.daily.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _DailyRow(
                day: city.daily[i],
                controller: controller,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({required this.day, required this.controller});

  final DayForecast day;
  final WeatherController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        ConditionIconBadge(condition: day.condition, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(day.label, style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                day.condition.label,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(controller.formatTemp(day.highC), style: textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              controller.formatTemp(day.lowC),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CityPickerSheet extends StatelessWidget {
  const _CityPickerSheet({
    required this.controller,
    required this.scrollController,
  });

  final WeatherController controller;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedId = controller.selectedCityId;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.only(top: 12, bottom: bottomInset + 24),
      children: [
        const SheetGrabHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
          child: SheetHeader(
            title: 'اختر المدينة',
            subtitle:
                '${citiesCountLabel(controller.cities.length)} عبر ولايات السودان',
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
        for (final city in controller.cities)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: ListTile(
              selected: city.id == selectedId,
              selectedTileColor: scheme.secondaryContainer.withValues(
                alpha: 0.55,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              leading: ConditionIconBadge(condition: city.condition, size: 44),
              title: Text(city.name, style: textTheme.titleMedium),
              subtitle: Text(
                '${city.state} · ${city.condition.label}',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.formatTemp(city.tempC),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (city.id == selectedId) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ],
                ],
              ),
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pop(city.id);
              },
            ),
          ),
      ],
    );
  }
}
