import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_153/main.dart';

void main() {
  testWidgets('renders the expense tracker with sample data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Lunch with team'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
