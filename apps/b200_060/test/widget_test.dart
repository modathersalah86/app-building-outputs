import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_060/main.dart';

void main() {
  testWidgets('renders the workout log and adds an exercise', (tester) async {
    await tester.pumpWidget(const WorkoutApp());
    await tester.pumpAndSettle();

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.text('Log exercise'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Bench press');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('3 sets × 10 reps'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
  });
}
