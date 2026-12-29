import 'package:flutter/material.dart';

import 'models.dart';
import 'screens/admin_shell.dart';
import 'screens/auth_screen.dart';
import 'screens/shop_shell.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  runApp(MitsukiApp(store: AppStore()));
}

class MitsukiApp extends StatelessWidget {
  const MitsukiApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final AppUser? user = store.currentUser;
          final Widget home;
          if (user == null) {
            home = const AuthScreen();
          } else if (user.isAdmin) {
            home = AdminShell(key: ValueKey<String>('admin-${user.id}'));
          } else {
            home = ShopShell(key: ValueKey<String>('shop-${user.id}'));
          }

          return MaterialApp(
            title: 'ميتسوكي ستور',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: ThemeMode.system,
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: home,
          );
        },
      ),
    );
  }
}
