import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('renders the memorial home shell and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MemorialApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(IndexedStack), findsOneWidget);
    expect(find.text('نصب تذكاري'), findsWidgets);
    expect(find.text('الرئيسية'), findsOneWidget);
  });
}
