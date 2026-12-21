import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp>
    with WidgetsBindingObserver {
  late final bool _ownsStore = widget.store == null;
  late final HabitStore _store = widget.store ?? HabitStore();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 93',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
