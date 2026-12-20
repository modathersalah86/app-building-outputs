import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_3_0/main.dart';

void main() {
  testWidgets('shows the daily checklist shell', (tester) async {
    await tester.pumpWidget(const LoadThreeOhApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 2L water'), findsOneWidget);
  });
}
