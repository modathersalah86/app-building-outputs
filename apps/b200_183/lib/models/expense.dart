import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', '🍔', Color(0xFFEF6C00)),
  transport('Transport', '🚗', Color(0xFF1565C0)),
  housing('Housing', '🏠', Color(0xFF6A1B9A)),
  shopping('Shopping', '🛍️', Color(0xFFAD1457)),
  entertainment('Entertainment', '🎬', Color(0xFF00838F)),
  health('Health', '💊', Color(0xFF2E7D32)),
  other('Other', '📦', Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.emoji, this.color);

  final String label;
  final String emoji;
  final Color color;
}

class Expense {
  Expense({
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

const List<String> _months = [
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

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatShortDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}';
