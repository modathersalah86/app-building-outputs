import 'package:bound_b200_097/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('habit tracker renders and checks off a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BoundApp());

    expect(find.text('Bound b200_097'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);

    await tester.tap(find.text('Exercise'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 4'), findsOneWidget);
  });
}
