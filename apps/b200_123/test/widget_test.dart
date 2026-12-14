import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_123/main.dart';

void main() {
  testWidgets('expense tracker shows its summary and add action', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Bound b200_123'), findsOneWidget);
    expect(find.text('Spent this month'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
