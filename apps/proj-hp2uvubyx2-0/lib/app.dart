import 'package:flutter/material.dart';

import 'data/note_store.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class SimpleNotesApp extends StatelessWidget {
  const SimpleNotesApp({super.key, required this.store});

  final NoteStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
