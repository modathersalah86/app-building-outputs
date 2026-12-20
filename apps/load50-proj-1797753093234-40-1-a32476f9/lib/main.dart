import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(HabitApp(store: HabitStore()));
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 40-1',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HabitScope(
        store: store,
        child: const HomeShell(),
      ),
    );
  }
}
