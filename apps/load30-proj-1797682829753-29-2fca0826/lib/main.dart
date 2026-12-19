import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LoadTest29App());
}

/// Load Test 29: a small habit tracker with a daily checklist.
class LoadTest29App extends StatelessWidget {
  const LoadTest29App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Test 29',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
