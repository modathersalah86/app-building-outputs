import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial})
      : _expenses = initial == null ? <Expense>[] : [...initial];

  final List<Expense> _expenses;
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get visibleExpenses {
    final list = [..._expenses];
    if (_filter != null) {
      list.removeWhere((expense) => expense.category != _filter);
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get visibleTotal =>
      visibleExpenses.fold(0, (sum, expense) => sum + expense.amount);

  int get totalCount => _expenses.length;

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-${DateTime.now().microsecondsSinceEpoch}-${_expenses.length}',
        title: title,
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  Expense? remove(String id) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return null;
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }
}
