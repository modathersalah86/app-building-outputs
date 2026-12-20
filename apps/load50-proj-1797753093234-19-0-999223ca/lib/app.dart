import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_tracker_controller.dart';
import 'theme/app_theme.dart';

class Load190App extends StatefulWidget {
  const Load190App({super.key, this.controller});

  final HabitTrackerController? controller;

  @override
  State<Load190App> createState() => _Load190AppState();
}

class _Load190AppState extends State<Load190App> {
  late final HabitTrackerController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HabitTrackerController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 19-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(controller: _controller),
    );
  }
}
