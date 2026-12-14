import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initialExpenses})
      : _expenses = initialExpenses ?? <Expense>[];

  factory ExpenseStore.seeded() {
    final DateTime now = DateTime.now();
    return ExpenseStore(initialExpenses: <Expense>[
      Expense(
        id: 'sample-1',
        title: 'Lunch with team',
        amountCents: 1850,
        categoryId: 'food',
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'sample-2',
        title: 'Metro card top-up',
        amountCents: 3000,
        categoryId: 'transport',
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'sample-3',
        title: 'Internet bill',
        amountCents: 4599,
        categoryId: 'bills',
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'sample-4',
        title: 'Cinema tickets',
        amountCents: 2400,
        categoryId: 'fun',
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  final List<Expense> _expenses;
  String? _selectedCategoryId;

  String? get selectedCategoryId => _selectedCategoryId;

  bool get hasAnyExpenses => _expenses.isNotEmpty;

  List<Expense> get visibleExpenses {
    final List<Expense> list = _selectedCategoryId == null
        ? List<Expense>.from(_expenses)
        : _expenses
            .where((Expense expense) => expense.categoryId == _selectedCategoryId)
            .toList();
    list.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return list;
  }

  int get visibleTotalCents {
    return visibleExpenses.fold<int>(
      0,
      (int sum, Expense expense) => sum + expense.amountCents,
    );
  }

  void selectCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) {
      return;
    }
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void restoreExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((Expense expense) => expense.id == id);
    notifyListeners();
  }
}
