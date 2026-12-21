import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_68/main.dart';

void main() {
  testWidgets('all screens lay out at large text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const Stress68App());
    await tester.pumpAndSettle();

    final todayScroll = find.descendant(
      of: find.byKey(const Key('today-screen')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Add a habit'),
      200,
      scrollable: todayScroll,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Stretch for five minutes');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Stretch for five minutes'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    final habitsScroll = find.descendant(
      of: find.byKey(const Key('habits-screen')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('New habit'),
      200,
      scrollable: habitsScroll,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    final progressScroll = find.descendant(
      of: find.byKey(const Key('progress-screen')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Add a habit'),
      200,
      scrollable: progressScroll,
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Add a habit'),
      400,
      scrollable: progressScroll,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('dark theme lays out at large text scale', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const Stress68App());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-screen')), findsOneWidget);
  });
}
