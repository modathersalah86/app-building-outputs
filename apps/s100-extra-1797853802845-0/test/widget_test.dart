import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_0/app.dart';

void main() {
  testWidgets('habit tracker shows the daily checklist and toggles a habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressZeroApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 6 glasses of water'), findsOneWidget);

    await tester.tap(find.text('Drink 6 glasses of water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 habits done'), findsOneWidget);
  });
}
