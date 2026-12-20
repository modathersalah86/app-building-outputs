import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_35_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (tester) async {
    await tester.pumpWidget(const Load35App());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('1 of 3 habits'), findsOneWidget);

    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 3 habits'), findsOneWidget);
  });
}
