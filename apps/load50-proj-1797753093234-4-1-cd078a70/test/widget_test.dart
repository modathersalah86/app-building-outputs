import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_4_1/app.dart';

void main() {
  testWidgets('shows today checklist and switches to habits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.text('Your daily routine'), findsOneWidget);
  });
}
