import 'package:flutter/material.dart';

import 'models/expense.dart';
import 'models/expense_category.dart';
import 'screens/home_screen.dart';
import 'state/expense_store.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  late final ExpenseStore _store = ExpenseStore(initial: _seedExpenses());

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: HomeScreen(store: _store),
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2E7D32),
    brightness: brightness,
  );
  return ThemeData(useMaterial3: true, colorScheme: scheme);
}

List<Expense> _seedExpenses() {
  final now = DateTime.now();
  return [
    Expense(
      id: 'seed-1',
      title: 'Weekly groceries',
      amount: 54.20,
      category: ExpenseCategory.food,
      date: now.subtract(const Duration(hours: 4)),
    ),
    Expense(
      id: 'seed-2',
      title: 'Monthly bus pass',
      amount: 42.00,
      category: ExpenseCategory.transport,
      date: now.subtract(const Duration(days: 1)),
    ),
    Expense(
      id: 'seed-3',
      title: 'Electricity bill',
      amount: 78.35,
      category: ExpenseCategory.bills,
      date: now.subtract(const Duration(days: 2)),
    ),
    Expense(
      id: 'seed-4',
      title: 'Running shoes',
      amount: 89.99,
      category: ExpenseCategory.shopping,
      date: now.subtract(const Duration(days: 4)),
    ),
  ];
}
