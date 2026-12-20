import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_40_1/main.dart';
import 'package:load_40_1/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and weekly progress', (tester) async {
    await tester.pumpWidget(HabitApp(store: HabitStore()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('7 day streak'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('The last seven days'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Your streaks'), findsOneWidget);
  });
}
