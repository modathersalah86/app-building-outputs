import 'package:flutter/material.dart';

/// Spending categories used across the app. Each carries its own label, icon
/// and accent color so the UI stays consistent.
enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFE53935)),
  transport('Transport', Icons.directions_bus, Color(0xFF1E88E5)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF8E24AA)),
  bills('Bills', Icons.receipt_long, Color(0xFFF57C00)),
  entertainment('Entertainment', Icons.movie, Color(0xFF00897B)),
  health('Health', Icons.medical_services, Color(0xFF43A047)),
  other('Other', Icons.category, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// A single in-memory expense record.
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

const List<String> _months = <String>[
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

/// Formats a date as e.g. "Dec 14, 2026" without pulling in intl.
String formatDate(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

/// Formats a dollar amount as e.g. "$1,234.50".
String formatMoney(double value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final digits = parts[0].split('').reversed.toList();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  final grouped = buffer.toString().split('').reversed.join();
  final sign = value < 0 ? '-' : '';
  return '$sign\$$grouped.${parts[1]}';
}
