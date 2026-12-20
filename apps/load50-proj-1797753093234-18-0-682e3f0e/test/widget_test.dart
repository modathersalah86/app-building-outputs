import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_18_0/main.dart';

void main() {
  testWidgets('renders the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Load180App());
    await tester.pumpAndSettle();

    expect(find.text('Load 18-0'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Morning walk'), findsWidgets);
  });
}
