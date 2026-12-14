import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF5350)),
  transport('Transport', Icons.directions_bus, Color(0xFF42A5F5)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFFAB47BC)),
  bills('Bills', Icons.receipt_long, Color(0xFFFFA726)),
  fun('Entertainment', Icons.movie, Color(0xFF26A69A)),
  health('Health', Icons.favorite, Color(0xFFEC407A)),
  other('Other', Icons.category, Color(0xFF78909C));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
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

  String get formattedDate => '${date.day}/${date.month}/${date.year}';
}
