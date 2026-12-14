import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFE53935)),
  transport('Transport', Icons.directions_bus, Color(0xFF1E88E5)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF8E24AA)),
  bills('Bills', Icons.receipt_long, Color(0xFFF57C00)),
  health('Health', Icons.health_and_safety, Color(0xFF43A047)),
  entertainment('Entertainment', Icons.movie, Color(0xFFD81B60)),
  other('Other', Icons.category, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
