import 'package:bound_b200_173/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('Lunch with team'), findsOneWidget);
  });
}
