import 'package:flutter/foundation.dart';

import 'expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses
      ..add(
        Expense(
          id: 'seed-coffee',
          title: 'Morning coffee',
          amount: 4.75,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(hours: 2)),
        ),
      )
      ..add(
        Expense(
          id: 'seed-metro',
          title: 'Metro card top-up',
          amount: 25,
          category: ExpenseCategory.transport,
          date: now.subtract(const Duration(hours: 5)),
        ),
      )
      ..add(
        Expense(
          id: 'seed-groceries',
          title: 'Groceries',
          amount: 64.20,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(days: 1)),
        ),
      )
      ..add(
        Expense(
          id: 'seed-internet',
          title: 'Internet bill',
          amount: 49.99,
          category: ExpenseCategory.bills,
          date: now.subtract(const Duration(days: 3)),
        ),
      )
      ..add(
        Expense(
          id: 'seed-pharmacy',
          title: 'Pharmacy',
          amount: 12.40,
          category: ExpenseCategory.health,
          date: now.subtract(const Duration(days: 4)),
        ),
      )
      ..add(
        Expense(
          id: 'seed-movie',
          title: 'Movie night',
          amount: 18,
          category: ExpenseCategory.entertainment,
          date: now.subtract(const Duration(days: 5)),
        ),
      );
    _sort();
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  List<Expense> get monthlyExpenses {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year &&
              expense.date.month == now.month,
        )
        .toList(growable: false);
  }

  double get monthlyTotal =>
      monthlyExpenses.fold(0, (total, expense) => total + expense.amount);

  double get todayTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year &&
              expense.date.month == now.month &&
              expense.date.day == now.day,
        )
        .fold(0, (total, expense) => total + expense.amount);
  }

  int get monthlyCount => monthlyExpenses.length;

  ExpenseCategory? get topCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in monthlyExpenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    if (totals.isEmpty) {
      return null;
    }
    return totals.entries
        .reduce((first, second) => first.value >= second.value ? first : second)
        .key;
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    final id = 'expense-${DateTime.now().microsecondsSinceEpoch}';
    _expenses.add(
      Expense(
        id: id,
        title: title,
        amount: amount,
        category: category,
        date: date,
      ),
    );
    _sort();
    notifyListeners();
  }

  void removeExpense(String id) {
    final removed = _expenses.indexWhere((expense) => expense.id == id);
    if (removed == -1) {
      return;
    }
    _expenses.removeAt(removed);
    notifyListeners();
  }

  void restoreExpense(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) {
      return;
    }
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void _sort() {
    _expenses.sort((first, second) {
      final byDate = second.date.compareTo(first.date);
      return byDate != 0 ? byDate : second.id.compareTo(first.id);
    });
  }
}
