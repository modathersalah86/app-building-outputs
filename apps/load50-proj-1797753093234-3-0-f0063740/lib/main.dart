import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LoadThreeOhApp());
}

class LoadThreeOhApp extends StatefulWidget {
  const LoadThreeOhApp({super.key});

  @override
  State<LoadThreeOhApp> createState() => _LoadThreeOhAppState();
}

class _LoadThreeOhAppState extends State<LoadThreeOhApp> {
  late final HabitStore _store;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 3-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
