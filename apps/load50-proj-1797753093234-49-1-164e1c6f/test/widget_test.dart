import 'package:flutter_test/flutter_test.dart';
import 'package:load_49_1/main.dart';

void main() {
  testWidgets('shows the daily checklist', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsWidgets);
  });
}
