import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  int _nextId = 1;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => _expenses.fold(0, (sum, expense) => sum + expense.amount);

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

  ExpenseCategory? get topCategory {
    final totals = totalsByCategory;
    if (totals.isEmpty) return null;
    return totals.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: 'e${_nextId++}',
        title: title.trim(),
        amount: amount,
        category: category,
        date: date ?? DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }

  void restore(Expense expense, int index) {
    final safeIndex = index.clamp(0, _expenses.length);
    _expenses.insert(safeIndex, expense);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    add(title: 'Lunch with team', amount: 18.75, category: ExpenseCategory.food, date: now);
    add(title: 'Monthly bus pass', amount: 42.00, category: ExpenseCategory.transport, date: now.subtract(const Duration(days: 1)));
    add(title: 'Running shoes', amount: 89.99, category: ExpenseCategory.shopping, date: now.subtract(const Duration(days: 2)));
    add(title: 'Electricity bill', amount: 64.20, category: ExpenseCategory.bills, date: now.subtract(const Duration(days: 4)));
    add(title: 'Movie night', amount: 22.50, category: ExpenseCategory.fun, date: now.subtract(const Duration(days: 5)));
  }
}
