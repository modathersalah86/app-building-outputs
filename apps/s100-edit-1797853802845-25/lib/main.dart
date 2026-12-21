import 'package:flutter/material.dart';

import 'data/habit_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatefulWidget {
  const StressApp({super.key});

  @override
  State<StressApp> createState() => _StressAppState();
}

class _StressAppState extends State<StressApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 25',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
