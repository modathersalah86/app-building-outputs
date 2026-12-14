import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_075/main.dart';

void main() {
  testWidgets('workout log renders its empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);
    expect(find.text('Add exercise'), findsOneWidget);
  });
}
