import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_19/main.dart';

void main() {
  testWidgets('shows the daily checklist and updates progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's progress"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('2 of 4 complete'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 complete'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Done today'), findsOneWidget);
  });
}
