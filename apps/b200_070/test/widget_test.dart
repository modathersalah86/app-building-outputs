import 'package:bound_b200_070/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the workout summary and seeded exercises', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
