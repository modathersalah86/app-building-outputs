import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress68App());
}

class Stress68App extends StatefulWidget {
  const Stress68App({
    super.key,
    this.store,
  });

  final HabitStore? store;

  @override
  State<Stress68App> createState() => _Stress68AppState();
}

class _Stress68AppState extends State<Stress68App> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 68',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
