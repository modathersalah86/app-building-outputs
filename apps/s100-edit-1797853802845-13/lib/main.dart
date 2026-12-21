import 'package:flutter/material.dart';

import 'screens/habit_shell.dart';
import 'theme/app_theme.dart';

void main() => runApp(const Stress13App());

class Stress13App extends StatelessWidget {
  const Stress13App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 13',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HabitShell(),
    );
  }
}
