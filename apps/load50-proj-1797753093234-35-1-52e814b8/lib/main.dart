import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/habit_scope.dart';

void main() => runApp(const Load35App());

class Load35App extends StatefulWidget {
  const Load35App({super.key});

  @override
  State<Load35App> createState() => _Load35AppState();
}

class _Load35AppState extends State<Load35App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: _store,
      child: MaterialApp(
        title: 'Load 35-1',
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
