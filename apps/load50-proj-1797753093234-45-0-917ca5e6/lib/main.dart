import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const HabitApp());
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key, this.store});

  final HabitStore? store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 45-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeShell(store: store),
    );
  }
}
