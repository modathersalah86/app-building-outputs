import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress31App());
}

class Stress31App extends StatelessWidget {
  const Stress31App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 31',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
