import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_4/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress4App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
