import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;
  int _nextId = 0;

  ExpenseCategory? get filter => _filter;

  int get count => _expenses.length;

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  List<Expense> get visibleExpenses {
    final List<Expense> list = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses
              .where((expense) => expense.category == _filter)
              .toList(growable: false);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(
      Expense(
        id: '${_nextId++}',
        title: title,
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final List<Expense> seed = [
      Expense(
        id: '${_nextId++}',
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 2)),
      ),
      Expense(
        id: '${_nextId++}',
        title: 'Bus pass',
        amount: 30,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: '${_nextId++}',
        title: 'Movie tickets',
        amount: 15.5,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: '${_nextId++}',
        title: 'Coffee',
        amount: 4.25,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 3)),
      ),
    ];
    _expenses.addAll(seed);
  }
}
