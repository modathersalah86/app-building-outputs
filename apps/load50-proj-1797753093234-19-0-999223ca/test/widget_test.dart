import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_19_0/app.dart';
import 'package:load_19_0/widgets/checklist_tile.dart';

void main() {
  testWidgets('shows the daily checklist shell', (WidgetTester tester) async {
    await tester.pumpWidget(const Load190App());
    await tester.pumpAndSettle();

    expect(find.text('Load 19-0'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily load'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Daily checklist'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(ChecklistTile), findsWidgets);
    expect(find.text('Drink 2L water'), findsOneWidget);
  });
}
