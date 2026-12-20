import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_45_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.byType(CustomScrollView), findsWidgets);
  });
}
