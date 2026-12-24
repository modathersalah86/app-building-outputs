import 'package:flutter/foundation.dart';

import '../data/sudan_weather_data.dart';
import '../models/weather_city.dart';
import '../utils/arabic_labels.dart';

enum TemperatureUnit {
  celsius('°م'),
  fahrenheit('°ف');

  const TemperatureUnit(this.symbol);

  final String symbol;
}

enum CitySort {
  recommended('الافتراضي'),
  hottest('الأعلى حرارة'),
  coolest('الأقل حرارة'),
  alphabetical('أبجدي');

  const CitySort(this.label);

  final String label;
}

class WeatherController extends ChangeNotifier {
  factory WeatherController({List<WeatherCity>? cities, DateTime? now}) {
    final today = now ?? DateTime.now();
    return WeatherController._(
      today,
      List.unmodifiable(cities ?? buildSudanWeather(now: today)),
    );
  }

  WeatherController._(this._today, this.cities);

  static const String defaultCityId = 'khartoum';

  final DateTime _today;
  final List<WeatherCity> cities;

  String _selectedCityId = defaultCityId;
  final Set<String> _favoriteIds = {'khartoum', 'portsudan'};
  TemperatureUnit _unit = TemperatureUnit.celsius;
  String _query = '';
  WeatherCondition? _conditionFilter;
  String? _stateFilter;
  bool _favoritesOnly = false;
  CitySort _sort = CitySort.recommended;

  String get selectedCityId => _selectedCityId;

  WeatherCity get selectedCity {
    for (final city in cities) {
      if (city.id == _selectedCityId) return city;
    }
    return cities.first;
  }

  TemperatureUnit get unit => _unit;
  String get query => _query;
  WeatherCondition? get conditionFilter => _conditionFilter;
  String? get stateFilter => _stateFilter;
  bool get favoritesOnly => _favoritesOnly;
  CitySort get sort => _sort;

  String get todayLabel =>
      '${weekdayName(_today.weekday)} ${_today.day} ${monthName(_today.month)}';

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _conditionFilter != null ||
      _stateFilter != null ||
      _favoritesOnly ||
      _sort != CitySort.recommended;

  int get advancedFilterCount {
    var count = 0;
    if (_conditionFilter != null) count++;
    if (_stateFilter != null) count++;
    if (_favoritesOnly) count++;
    if (_sort != CitySort.recommended) count++;
    return count;
  }

  List<String> get states {
    final seen = <String>{};
    return [
      for (final city in cities)
        if (seen.add(city.state)) city.state,
    ];
  }

  List<WeatherCity> get favoriteCities => List.unmodifiable(
        cities.where((city) => _favoriteIds.contains(city.id)),
      );

  bool isFavorite(String id) => _favoriteIds.contains(id);

  List<WeatherCity> get filteredCities {
    final q = _query.trim().toLowerCase();
    final result = cities.where((city) {
      if (_favoritesOnly && !_favoriteIds.contains(city.id)) return false;
      if (_conditionFilter != null && city.condition != _conditionFilter) {
        return false;
      }
      if (_stateFilter != null && city.state != _stateFilter) return false;
      if (q.isNotEmpty) {
        final haystack =
            '${city.name} ${city.state} ${city.condition.label} ${city.advisory}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case CitySort.recommended:
        break;
      case CitySort.hottest:
        result.sort((a, b) {
          final byTemp = b.tempC.compareTo(a.tempC);
          return byTemp != 0 ? byTemp : a.name.compareTo(b.name);
        });
      case CitySort.coolest:
        result.sort((a, b) {
          final byTemp = a.tempC.compareTo(b.tempC);
          return byTemp != 0 ? byTemp : a.name.compareTo(b.name);
        });
      case CitySort.alphabetical:
        result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  void selectCity(String id) {
    if (cities.every((city) => city.id != id) || _selectedCityId == id) {
      return;
    }
    _selectedCityId = id;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void toggleUnit() {
    _unit = _unit == TemperatureUnit.celsius
        ? TemperatureUnit.fahrenheit
        : TemperatureUnit.celsius;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setConditionFilter(WeatherCondition? value) {
    if (_conditionFilter == value) return;
    _conditionFilter = value;
    notifyListeners();
  }

  void setStateFilter(String? value) {
    if (_stateFilter == value) return;
    _stateFilter = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  void setSort(CitySort value) {
    if (_sort == value) return;
    _sort = value;
    notifyListeners();
  }

  void resetFilters() {
    _query = '';
    _conditionFilter = null;
    _stateFilter = null;
    _favoritesOnly = false;
    _sort = CitySort.recommended;
    notifyListeners();
  }

  int _displayTemperature(int celsius) {
    if (_unit == TemperatureUnit.celsius) return celsius;
    return (celsius * 9 / 5 + 32).round();
  }

  String formatTemp(int celsius) => '${_displayTemperature(celsius)}°';
}
