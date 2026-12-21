import 'package:flutter/material.dart';

import 'screens/habit_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

class StressZeroApp extends StatefulWidget {
  const StressZeroApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<StressZeroApp> createState() => _StressZeroAppState();
}

class _StressZeroAppState extends State<StressZeroApp> {
  late final HabitStore _store = widget.store ?? HabitStore();

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HabitShell(store: _store),
    );
  }
}
