import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'store.dart';

void main() => runApp(const BoundExpenseApp());

class BoundExpenseApp extends StatelessWidget {
  const BoundExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2E7D32);
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeScreen(store: ExpenseStore.seeded()),
    );
  }
}
