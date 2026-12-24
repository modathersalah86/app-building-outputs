import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/cities_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'state/weather_controller.dart';
import 'theme/app_theme.dart';

void main() => runApp(const SudanWeatherApp());

class SudanWeatherApp extends StatefulWidget {
  const SudanWeatherApp({super.key});

  @override
  State<SudanWeatherApp> createState() => _SudanWeatherAppState();
}

class _SudanWeatherAppState extends State<SudanWeatherApp> {
  late final WeatherController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WeatherController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'طقس السودان',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: WeatherShell(controller: _controller),
    );
  }
}

class WeatherShell extends StatefulWidget {
  const WeatherShell({super.key, required this.controller});

  final WeatherController controller;

  @override
  State<WeatherShell> createState() => _WeatherShellState();
}

class _WeatherShellState extends State<WeatherShell> {
  int _index = 0;

  void _selectTab(int index) {
    if (_index == index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _openCity(String id) {
    widget.controller.selectCity(id);
    HapticFeedback.lightImpact();
    setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(controller: widget.controller),
          CitiesScreen(
            controller: widget.controller,
            onOpenCity: _openCity,
          ),
          FavoritesScreen(
            controller: widget.controller,
            onOpenCity: _openCity,
            onExplore: () => _selectTab(1),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_city_outlined),
            selectedIcon: Icon(Icons.location_city_rounded),
            label: 'المدن',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'المفضلة',
          ),
        ],
      ),
    );
  }
}
