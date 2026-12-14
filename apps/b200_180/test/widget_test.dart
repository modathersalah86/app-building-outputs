import 'package:bound_b200_180/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('logs an exercise, adjusts reps, and saves a workout',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BoundApp());

    expect(find.text('Bound'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Add exercise'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Bench Press'));
    await tester.pump();
    final Finder submit = find.byKey(const ValueKey<String>('submit-exercise'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('3 sets · 30 reps'), findsOneWidget);
    expect(find.text('0/3 done'), findsOneWidget);

    final Finder increaseReps = find.byTooltip('Increase reps, set 1');
    await tester.ensureVisible(increaseReps);
    await tester.pumpAndSettle();
    await tester.tap(increaseReps);
    await tester.pump();

    expect(find.text('3 sets · 31 reps'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark set 1 as done'));
    await tester.pump();
    expect(find.text('1/3 done'), findsOneWidget);

    final Finder finish = find.text('Finish workout');
    await tester.ensureVisible(finish);
    await tester.pumpAndSettle();
    await tester.tap(finish);
    await tester.pumpAndSettle();

    expect(find.text('All time'), findsOneWidget);
    expect(find.text('Workout saved to history.'), findsOneWidget);
    expect(find.text('1 exercise'), findsOneWidget);

    await tester.tap(find.text('Workout'));
    await tester.pumpAndSettle();
    expect(find.text('FINISHED SESSION'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
