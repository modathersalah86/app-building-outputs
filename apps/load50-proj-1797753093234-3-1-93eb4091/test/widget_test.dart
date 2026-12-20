import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_3_1/main.dart';
import 'package:load_3_1/widgets/habit_check_tile.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 3-1'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(HabitCheckTile), findsNWidgets(4));
    expect(find.text('Morning stretch'), findsOneWidget);
  });
}
