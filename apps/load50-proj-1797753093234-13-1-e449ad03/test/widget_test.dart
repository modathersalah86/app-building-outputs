import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_13_1/app.dart';

void main() {
  testWidgets('renders the daily checklist with progress and navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
