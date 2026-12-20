import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Load180App());
}

class Load180App extends StatefulWidget {
  const Load180App({super.key});

  @override
  State<Load180App> createState() => _Load180AppState();
}

class _Load180AppState extends State<Load180App> {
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
        title: 'Load 18-0',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
