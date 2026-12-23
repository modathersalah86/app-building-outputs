import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/memorial_controller.dart';
import '../utils/format.dart';
import '../widgets/bottom_sheets.dart';
import 'favorites_screen.dart';
import 'gallery_screen.dart';
import 'home_screen.dart';

class MemorialShell extends StatefulWidget {
  const MemorialShell({super.key, required this.controller});

  final MemorialController controller;

  @override
  State<MemorialShell> createState() => _MemorialShellState();
}

class _MemorialShellState extends State<MemorialShell> {
  int _index = 0;

  void _selectDestination(int index) {
    if (index == _index) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _openGallery() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_index != 1) {
      HapticFeedback.selectionClick();
      setState(() => _index = 1);
    }
  }

  void _openAbout() {
    HapticFeedback.selectionClick();
    showAboutMemorialSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(
            controller: widget.controller,
            onExplore: _openGallery,
            onAbout: _openAbout,
          ),
          GalleryScreen(controller: widget.controller),
          FavoritesScreen(
            controller: widget.controller,
            onExplore: _openGallery,
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
        ),
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, Widget? child) {
            final int count = widget.controller.favoriteCount;
            final Badge favoriteBadge = Badge(
              isLabelVisible: count > 0,
              label: Text(arabicDigits(count)),
              backgroundColor: scheme.tertiary,
              textColor: scheme.onTertiary,
              child: const Icon(Icons.favorite_border_rounded),
            );
            final Badge selectedFavoriteBadge = Badge(
              isLabelVisible: count > 0,
              label: Text(arabicDigits(count)),
              backgroundColor: scheme.tertiary,
              textColor: scheme.onTertiary,
              child: const Icon(Icons.favorite_rounded),
            );
            return NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _selectDestination,
              destinations: <NavigationDestination>[
                const NavigationDestination(
                  icon: Icon(Icons.account_balance_outlined),
                  selectedIcon: Icon(Icons.account_balance_rounded),
                  label: 'الرئيسية',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.photo_library_outlined),
                  selectedIcon: Icon(Icons.photo_library_rounded),
                  label: 'المعرض',
                ),
                NavigationDestination(
                  icon: favoriteBadge,
                  selectedIcon: selectedFavoriteBadge,
                  label: 'المفضلة',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
