import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'home_screen.dart';
import 'loyalty_screen.dart';
import 'phrases_screen.dart';
import 'respect_screen.dart';
import 'theme.dart';

void main() {
  runApp(const KokachanApp());
}

class KokachanApp extends StatefulWidget {
  const KokachanApp({super.key});

  @override
  State<KokachanApp> createState() => _KokachanAppState();
}

class _KokachanAppState extends State<KokachanApp> {
  late final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'تعلم التواضع مع كوكشن',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tabIndex = 0;

  void _openTab(int tab, {String? category}) {
    if (category != null) {
      AppScope.of(context).showCategory(category);
    }
    if (_tabIndex != tab) {
      setState(() => _tabIndex = tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(onOpenTab: _openTab),
          const PhrasesScreen(),
          const RespectScreen(),
          LoyaltyScreen(onOpenLovePhrases: () => _openTab(1, category: 'love')),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories_rounded),
            label: 'التواضع',
          ),
          NavigationDestination(
            icon: Icon(Icons.handshake_outlined),
            selectedIcon: Icon(Icons.handshake_rounded),
            label: 'التعامل',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'الوفاء',
          ),
        ],
      ),
    );
  }
}
