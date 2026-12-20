import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_36_0/app.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const Load360App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
