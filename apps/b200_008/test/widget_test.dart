import 'package:bound_b200_008/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds an expense and updates the total', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-expense-fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('title-field')), 'Coffee');
    await tester.enterText(find.byKey(const Key('amount-field')), '4.50');
    await tester.tap(find.byKey(const Key('save-expense')));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('\u00244.50'), findsWidgets);
  });
}
