import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_43_0/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsWidgets);
  });
}
