import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_065/main.dart';

void main() {
  testWidgets('renders the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Bound b200_065'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Add exercise'), findsOneWidget);
  });
}
