import 'package:flutter/material.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const List<ExpenseCategory> kCategories = <ExpenseCategory>[
  ExpenseCategory(
    id: 'food',
    label: 'Food',
    icon: Icons.restaurant,
    color: Color(0xFFEF6C00),
  ),
  ExpenseCategory(
    id: 'transport',
    label: 'Transport',
    icon: Icons.directions_bus,
    color: Color(0xFF1565C0),
  ),
  ExpenseCategory(
    id: 'shopping',
    label: 'Shopping',
    icon: Icons.shopping_bag,
    color: Color(0xFF6A1B9A),
  ),
  ExpenseCategory(
    id: 'bills',
    label: 'Bills',
    icon: Icons.receipt_long,
    color: Color(0xFF00695C),
  ),
  ExpenseCategory(
    id: 'health',
    label: 'Health',
    icon: Icons.favorite,
    color: Color(0xFFC62828),
  ),
  ExpenseCategory(
    id: 'fun',
    label: 'Fun',
    icon: Icons.movie,
    color: Color(0xFFAD1457),
  ),
  ExpenseCategory(
    id: 'other',
    label: 'Other',
    icon: Icons.category,
    color: Color(0xFF546E7A),
  ),
];

ExpenseCategory categoryById(String id) {
  return kCategories.firstWhere(
    (ExpenseCategory category) => category.id == id,
    orElse: () => kCategories.last,
  );
}
