import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_24/app.dart';

void main() {
  testWidgets('shows the daily checklist and navigates between sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress24App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('0 of 4 done'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 done'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('My habits'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
