import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(Stress64App(store: HabitStore()));
}

class Stress64App extends StatelessWidget {
  const Stress64App({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Stress 64',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: store.themeMode,
          home: HomeShell(store: store),
        );
      },
    );
  }
}
