import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial}) : _expenses = [...?initial] {
    _sort();
  }

  factory ExpenseStore.seeded() => ExpenseStore(initial: _seedExpenses());

  final List<Expense> _expenses;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void remove(String id) {
    final before = _expenses.length;
    _expenses.removeWhere((expense) => expense.id == id);
    if (_expenses.length != before) {
      notifyListeners();
    }
  }

  void restore(Expense expense) => add(expense);

  void _sort() {
    _expenses.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }
}

List<Expense> _seedExpenses() {
  final now = DateTime.now();
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  return [
    Expense(
      id: 'seed-1',
      title: 'Weekly groceries',
      amount: 54.30,
      category: ExpenseCategory.food,
      date: daysAgo(1),
    ),
    Expense(
      id: 'seed-2',
      title: 'Metro card top-up',
      amount: 25.00,
      category: ExpenseCategory.transport,
      date: daysAgo(2),
    ),
    Expense(
      id: 'seed-3',
      title: 'Electricity bill',
      amount: 68.40,
      category: ExpenseCategory.bills,
      date: daysAgo(4),
    ),
    Expense(
      id: 'seed-4',
      title: 'Cinema tickets',
      amount: 21.00,
      category: ExpenseCategory.entertainment,
      date: daysAgo(6),
    ),
    Expense(
      id: 'seed-5',
      title: 'Pharmacy',
      amount: 16.75,
      category: ExpenseCategory.health,
      date: daysAgo(9),
    ),
  ];
}
