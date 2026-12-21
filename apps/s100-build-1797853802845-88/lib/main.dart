import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const Stress88App());
}

class Stress88App extends StatefulWidget {
  const Stress88App({super.key});

  @override
  State<Stress88App> createState() => _Stress88AppState();
}

class _Stress88AppState extends State<Stress88App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 88',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: RootShell(store: _store),
    );
  }
}
