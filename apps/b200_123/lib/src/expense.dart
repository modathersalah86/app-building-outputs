import 'package:flutter/material.dart';

enum ExpenseCategory {
  food,
  transport,
  shopping,
  bills,
  health,
  entertainment,
  other,
}

extension ExpenseCategoryDetails on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.entertainment => 'Fun',
        ExpenseCategory.other => 'Other',
      };

  IconData get icon => switch (this) {
        ExpenseCategory.food => Icons.restaurant,
        ExpenseCategory.transport => Icons.directions_bus,
        ExpenseCategory.shopping => Icons.shopping_bag,
        ExpenseCategory.bills => Icons.receipt_long,
        ExpenseCategory.health => Icons.favorite,
        ExpenseCategory.entertainment => Icons.movie,
        ExpenseCategory.other => Icons.category,
      };

  Color get color => switch (this) {
        ExpenseCategory.food => const Color(0xFFE07A3F),
        ExpenseCategory.transport => const Color(0xFF3F77C9),
        ExpenseCategory.shopping => const Color(0xFF8B5ABA),
        ExpenseCategory.bills => const Color(0xFFB58A2A),
        ExpenseCategory.health => const Color(0xFFD05252),
        ExpenseCategory.entertainment => const Color(0xFFC24E8C),
        ExpenseCategory.other => const Color(0xFF77808A),
      };
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}

String formatCurrency(double amount) {
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${amount < 0 ? '-' : ''}\$$whole.${parts.last}';
}

String formatExpenseDate(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final startOfToday = DateTime(reference.year, reference.month, reference.day);
  final startOfDate = DateTime(date.year, date.month, date.day);
  final daysAgo = startOfToday.difference(startOfDate).inDays;

  if (daysAgo == 0) {
    return 'Today';
  }
  if (daysAgo == 1) {
    return 'Yesterday';
  }
  if (daysAgo > 1 && daysAgo < 7) {
    return '$daysAgo days ago';
  }
  return formatFullDate(date);
}

String formatFullDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
