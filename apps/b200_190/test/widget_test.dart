import 'package:flutter_test/flutter_test.dart';
import 'package:bound_b200_190/main.dart';

void main() {
  testWidgets('renders the workout log with sample data', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Workout summary'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Add set'), findsWidgets);
  });
}
