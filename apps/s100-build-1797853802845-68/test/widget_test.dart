import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_68/main.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const Stress68App());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('today-screen')), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 done'), findsOneWidget);
  });
}
