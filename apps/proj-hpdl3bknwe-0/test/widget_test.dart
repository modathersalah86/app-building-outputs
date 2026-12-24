import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the Sudan weather home shell', (tester) async {
    await tester.pumpWidget(const SudanWeatherApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.textContaining('الخرطوم'), findsWidgets);
    expect(find.text('تغيير المدينة'), findsOneWidget);
  });
}
