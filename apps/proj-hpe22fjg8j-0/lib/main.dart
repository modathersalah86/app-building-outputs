import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/admin_screen.dart';
import 'screens/game_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/store_screen.dart';
import 'store_controller.dart';
import 'theme.dart';

void main() {
  runApp(const GameTopUpApp());
}

class GameTopUpApp extends StatefulWidget {
  const GameTopUpApp({super.key});

  @override
  State<GameTopUpApp> createState() => _GameTopUpAppState();
}

class _GameTopUpAppState extends State<GameTopUpApp> {
  late final StoreController _controller;

  @override
  void initState() {
    super.initState();
    _controller = StoreController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameTopUp Sudan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => HomeShell(controller: _controller),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final StoreController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goTo(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  Future<void> _openGame(String gameId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: widget.controller,
          gameId: gameId,
          onOrderPlaced: () {
            if (mounted) setState(() => _index = 1);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final activeCount = controller.activeOrdersCount;

    final Widget page = switch (_index) {
      0 => StoreScreen(
          controller: controller,
          onOpenAdmin: () => _goTo(2),
          onOrderPlaced: () => _goTo(1),
        ),
      1 => OrdersScreen(
          controller: controller,
          onShop: () => _goTo(0),
          onReorder: _openGame,
        ),
      _ => AdminScreen(controller: controller),
    };

    return Scaffold(
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'المتجر',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: activeCount,
              isLabelVisible: activeCount > 0,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge.count(
              count: activeCount,
              isLabelVisible: activeCount > 0,
              child: const Icon(Icons.receipt_long_rounded),
            ),
            label: 'طلباتي',
          ),
          const NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings_rounded),
            label: 'الإدارة',
          ),
        ],
      ),
    );
  }
}
