import 'package:flutter/foundation.dart';

import 'models.dart';

/// Holds the in-memory list of expenses and notifies listeners on changes.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial}) : _expenses = [...?initial];

  factory ExpenseStore.seeded() {
    final now = DateTime.now();
    return ExpenseStore(
      initial: [
        Expense(
          id: 'seed-1',
          title: 'Groceries',
          amount: 42.75,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(days: 1)),
        ),
        Expense(
          id: 'seed-2',
          title: 'Bus pass',
          amount: 18.00,
          category: ExpenseCategory.transport,
          date: now.subtract(const Duration(days: 2)),
        ),
        Expense(
          id: 'seed-3',
          title: 'Morning coffee',
          amount: 4.50,
          category: ExpenseCategory.food,
          date: now,
        ),
        Expense(
          id: 'seed-4',
          title: 'Electric bill',
          amount: 63.20,
          category: ExpenseCategory.bills,
          date: now.subtract(const Duration(days: 4)),
        ),
        Expense(
          id: 'seed-5',
          title: 'Movie night',
          amount: 15.00,
          category: ExpenseCategory.entertainment,
          date: now.subtract(const Duration(days: 6)),
        ),
      ],
    );
  }

  final List<Expense> _expenses;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total => _expenses.fold(0, (sum, expense) => sum + expense.amount);

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
