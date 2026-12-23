import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/shell.dart';
import 'state/memorial_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MemorialApp());
}

class MemorialApp extends StatefulWidget {
  const MemorialApp({super.key});

  @override
  State<MemorialApp> createState() => _MemorialAppState();
}

class _MemorialAppState extends State<MemorialApp> {
  late final MemorialController _controller = MemorialController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نصب تذكاري',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MemorialShell(controller: _controller),
    );
  }
}
