import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_8/main.dart';

void main() {
  testWidgets('shows the daily checklist and progress', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress8App());
    await tester.pumpAndSettle();

    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
