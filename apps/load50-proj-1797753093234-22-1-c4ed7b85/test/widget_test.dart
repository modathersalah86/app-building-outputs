import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:load_22_1/app.dart';

void main() {
  testWidgets('daily checklist updates when a habit is checked',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1500);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('2 of 4 habits complete'), findsOneWidget);

    await tester.tap(find.text('Drink 8 glasses'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 4 habits complete'), findsOneWidget);
  });
}
