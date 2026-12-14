import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_163/main.dart';

void main() {
  testWidgets('renders the expense tracker with a summary', (tester) async {
    await tester.pumpWidget(const BoundExpenseApp());
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
