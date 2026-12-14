import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// Holds every expense in memory and notifies listeners on changes.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  bool get isEmpty => _expenses.isEmpty;

  int get count => _expenses.length;

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  /// Total amount spent for each category that has at least one expense.
  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void removeById(String id) {
    final before = _expenses.length;
    _expenses.removeWhere((expense) => expense.id == id);
    if (_expenses.length != before) {
      notifyListeners();
    }
  }

  void clear() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Weekly groceries',
        amount: 82.40,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 4)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass top-up',
        amount: 30.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Running shoes',
        amount: 64.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 91.25,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Movie tickets',
        amount: 24.00,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 8)),
      ),
    ]);
  }
}
