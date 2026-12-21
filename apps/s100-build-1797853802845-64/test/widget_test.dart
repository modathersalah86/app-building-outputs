import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_64/main.dart';
import 'package:stress_64/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(Stress64App(store: HabitStore()));
    await tester.pumpAndSettle();

    expect(find.text('Stress 64'), findsWidgets);
    expect(find.text("Today's habits"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
