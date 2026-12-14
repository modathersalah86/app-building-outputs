import 'package:flutter/material.dart';

/// The fixed set of categories an expense can belong to.
enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF6A1B9A)),
  bills('Bills', Icons.receipt_long, Color(0xFF00838F)),
  health('Health', Icons.health_and_safety, Color(0xFFC62828)),
  entertainment('Entertainment', Icons.movie, Color(0xFF283593)),
  other('Other', Icons.category, Color(0xFF455A64));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// A single expense entry. Immutable once created.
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
