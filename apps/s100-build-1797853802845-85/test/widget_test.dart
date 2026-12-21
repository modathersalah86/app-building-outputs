import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_85/main.dart';

void main() {
  testWidgets('shows the daily checklist, progress, and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const Stress85App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Habits'), findsOneWidget);
  });

  testWidgets('lays out cleanly on a small phone at 135% text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const Stress85App());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
